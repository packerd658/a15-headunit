package com.andrerinas.openheadunit.carhome

import android.Manifest
import android.animation.ObjectAnimator
import android.animation.ValueAnimator
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.res.ColorStateList
import android.graphics.Color
import android.content.pm.PackageManager
import android.hardware.usb.UsbManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Looper
import android.os.SystemClock
import android.widget.Toast
import android.os.Build
import android.os.Bundle
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.lifecycleScope
import androidx.lifecycle.repeatOnLifecycle
import com.andrerinas.openheadunit.App
import com.andrerinas.openheadunit.R
import com.andrerinas.openheadunit.aap.AapProjectionActivity
import com.andrerinas.openheadunit.aap.AapService
import com.andrerinas.openheadunit.connection.CommManager
import com.andrerinas.openheadunit.connection.ConnectionStage
import com.andrerinas.openheadunit.connection.ConnectionStageTracker
import com.andrerinas.openheadunit.main.MainActivity
import com.andrerinas.openheadunit.main.OnboardingActivity
import com.andrerinas.openheadunit.main.SettingsActivity
import com.andrerinas.openheadunit.utils.Settings
import com.andrerinas.openheadunit.utils.SystemUI
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.launch

/**
 * The car start screen. It is the home app's target, so it is what the unit shows after
 * boot and whenever Android Auto is not on screen: a clock, the connection status, and the
 * car's speed from the phone's own GPS. Connecting itself is untouched:
 * the service listens for USB and wireless as it does under the stock home screen, and the
 * projection screen opens over this one when a phone connects.
 */
class CarHomeActivity : AppCompatActivity() {

    private lateinit var statusDot: View
    private lateinit var statusTitle: TextView
    private lateinit var statusDetail: TextView
    private lateinit var mainButton: Button
    private lateinit var gpsState: TextView
    private lateinit var speed: TextView
    private lateinit var speedUnit: TextView
    private lateinit var heading: TextView

    private var pulse: ObjectAnimator? = null
    private var locationManager: LocationManager? = null
    private var lastFixAt = 0L
    private var projecting = false
    private var stage: ConnectionStage? = null

    private val prefs by lazy { getSharedPreferences(PREFS, Context.MODE_PRIVATE) }

    private val usbReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = renderStatus()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        requestedOrientation = Settings(this).screenOrientation.androidOrientation
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        setContentView(R.layout.activity_car_home)

        statusDot = findViewById(R.id.car_status_dot)
        statusTitle = findViewById(R.id.car_status_title)
        statusDetail = findViewById(R.id.car_status_detail)
        mainButton = findViewById(R.id.car_btn_main)
        gpsState = findViewById(R.id.car_gps_state)
        speed = findViewById(R.id.car_speed)
        speedUnit = findViewById(R.id.car_speed_unit)
        heading = findViewById(R.id.car_heading)

        mainButton.setOnClickListener {
            if (projecting) startActivity(AapProjectionActivity.intent(this))
            else openHeadUnitMenu()
        }
        findViewById<Button>(R.id.car_btn_headunit).setOnClickListener { openHeadUnitMenu() }
        findViewById<Button>(R.id.car_btn_settings).setOnClickListener {
            startActivity(Intent(this, SettingsActivity::class.java))
        }
        findViewById<Button>(R.id.car_btn_dashboard).setOnClickListener { openDashboard() }
        findViewById<View>(R.id.car_drive_card).setOnClickListener {
            if (hasLocation()) toggleUnits() else askForLocation()
        }

        // Keep content clear of the rounded corners and any cutout in immersive mode.
        val root = findViewById<View>(R.id.car_root)
        val basePad = intArrayOf(root.paddingLeft, root.paddingTop, root.paddingRight, root.paddingBottom)
        ViewCompat.setOnApplyWindowInsetsListener(root) { v, insets ->
            val cut = insets.getInsets(WindowInsetsCompat.Type.displayCutout())
            v.setPadding(basePad[0] + cut.left, basePad[1] + cut.top, basePad[2] + cut.right, basePad[3] + cut.bottom)
            insets
        }

        pulse = ObjectAnimator.ofFloat(statusDot, View.ALPHA, 1f, 0.25f).apply {
            duration = 900
            repeatMode = ValueAnimator.REVERSE
            repeatCount = ValueAnimator.INFINITE
        }

        // Connection status from the head unit's own state.
        val comm = App.provide(this).commManager
        lifecycleScope.launch {
            repeatOnLifecycle(Lifecycle.State.STARTED) {
                comm.connectionState.combine(ConnectionStageTracker.stage) { c, s -> c to s }.collect { (c, s) ->
                    projecting = c is CommManager.ConnectionState.Connected ||
                        c is CommManager.ConnectionState.StartingTransport ||
                        c is CommManager.ConnectionState.HandshakeComplete ||
                        c is CommManager.ConnectionState.TransportStarted
                    stage = s
                    renderStatus()
                }
            }
        }
        renderSpeed(null)
    }

    override fun onResume() {
        super.onResume()
        hideSystemBars()
        // Same as the stock home: make sure the service is up so USB and wireless are listened for.
        if (AapService.instance == null) {
            ContextCompat.startForegroundService(this, Intent(this, AapService::class.java))
        }
        // First run: the setup wizard (permissions, video test, connection choice) still applies.
        val settings = Settings(this)
        if (settings.onboardingVersion < OnboardingActivity.CURRENT_ONBOARDING_VERSION &&
            !OnboardingActivity.deferredThisSession) {
            startActivity(Intent(this, OnboardingActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        }
        val filter = IntentFilter().apply {
            addAction(UsbManager.ACTION_USB_DEVICE_ATTACHED)
            addAction(UsbManager.ACTION_USB_DEVICE_DETACHED)
        }
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(usbReceiver, filter, Context.RECEIVER_EXPORTED)
        else registerReceiver(usbReceiver, filter)
        startGps()
        renderStatus()
        handler.post(staleCheck)
    }

    override fun onPause() {
        super.onPause()
        try { unregisterReceiver(usbReceiver) } catch (_: IllegalArgumentException) { }
        locationManager?.removeUpdates(locationListener)
        handler.removeCallbacks(staleCheck)
        pulse?.cancel()
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) hideSystemBars()
    }

    /** This is the home screen: Back has nowhere to go. */
    @Deprecated("Deprecated in Java")
    override fun onBackPressed() { }

    /** Full screen the same way the projection screen does, using the head unit's own setting. */
    private fun hideSystemBars() {
        SystemUI.applySystemBars(window, Settings(this).fullscreenMode)
    }

    private fun openHeadUnitMenu() {
        startActivity(Intent(this, MainActivity::class.java))
    }

    // ------------------------------------------------------------------ connection status

    private fun usbDeviceName(): String? {
        val usb = getSystemService(Context.USB_SERVICE) as? UsbManager ?: return null
        val dev = usb.deviceList.values.firstOrNull() ?: return null
        val name = if (Build.VERSION.SDK_INT >= 21) listOfNotNull(dev.manufacturerName, dev.productName).joinToString(" ") else ""
        return name.ifBlank { "USB device" }
    }

    private fun renderStatus() {
        if (!::statusTitle.isInitialized) return
        val s = stage
        val usbName = usbDeviceName()
        when {
            projecting -> {
                setStatus(GREEN, "Android Auto is running", "Tap the button below to go back to it", pulsing = false)
                mainButton.text = "Back to Android Auto"
            }
            s != null -> {
                setStatus(AMBER, getString(s.label), usbName?.let { "Over USB: $it" } ?: "Plug in your phone or Carsifi, or connect wirelessly", pulsing = true)
                mainButton.text = "Connection details"
            }
            usbName != null -> {
                setStatus(AMBER, "$usbName plugged in", "Waiting for Android Auto to start", pulsing = true)
                mainButton.text = "Connect"
            }
            else -> {
                setStatus(GREY, "Waiting for your phone", "Plug in your phone or Carsifi, or connect wirelessly", pulsing = true)
                mainButton.text = "Connect"
            }
        }
    }

    private fun setStatus(color: Int, title: String, detail: String, pulsing: Boolean) {
        ViewCompat.setBackgroundTintList(statusDot, ColorStateList.valueOf(color))
        statusTitle.text = title
        statusDetail.text = detail
        if (pulsing) { if (pulse?.isStarted != true) pulse?.start() }
        else { pulse?.cancel(); statusDot.alpha = 1f }
    }

    // ------------------------------------------------------------------ driving card

    private val handler = android.os.Handler(Looper.getMainLooper())

    private val useKmh: Boolean get() = prefs.getBoolean(KEY_KMH, false)

    private fun toggleUnits() {
        prefs.edit().putBoolean(KEY_KMH, !useKmh).apply()
        speed.text = "--"
        speedUnit.text = if (useKmh) "km/h" else "mph"
    }

    private fun hasLocation() =
        checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED

    private fun askForLocation() {
        requestPermissions(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION), REQ_LOCATION)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_LOCATION) startGps()
    }

    private val locationListener = LocationListener { loc -> renderSpeed(loc) }

    /** Clears a stale speed when the GPS stops reporting (tunnel, parking garage). */
    private val staleCheck = object : Runnable {
        override fun run() {
            if (lastFixAt != 0L && SystemClock.elapsedRealtime() - lastFixAt > 5000) renderSpeed(null)
            handler.postDelayed(this, 1000)
        }
    }

    private fun startGps() {
        speedUnit.text = if (useKmh) "km/h" else "mph"
        if (!hasLocation()) { renderSpeed(null); return }
        val lm = getSystemService(Context.LOCATION_SERVICE) as? LocationManager ?: return
        locationManager = lm
        try {
            lm.requestLocationUpdates(LocationManager.GPS_PROVIDER, 1000L, 0f, locationListener, Looper.getMainLooper())
        } catch (_: Exception) { }
        renderSpeed(null)
    }

    private fun renderSpeed(loc: Location?) {
        if (loc == null) {
            speed.text = "--"
            heading.text = ""
            gpsState.text = if (hasLocation()) "Waiting for GPS" else "Tap to allow location"
            gpsState.setTextColor(GREY_TEXT)
            if (!hasLocation()) lastFixAt = 0L
            return
        }
        lastFixAt = SystemClock.elapsedRealtime()
        val mps = if (loc.hasSpeed()) loc.speed else 0f
        val value = if (useKmh) mps * 3.6f else mps * 2.23694f
        speed.text = if (value < 1f) "0" else Math.round(value).toString()
        heading.text = if (loc.hasBearing() && mps > 1f) "Heading ${compass(loc.bearing)}" else ""
        gpsState.text = "● GPS"
        gpsState.setTextColor(GREEN)
    }

    private fun compass(b: Float): String {
        val dirs = arrayOf("N", "NE", "E", "SE", "S", "SW", "W", "NW")
        return dirs[((b + 22.5f) / 45f).toInt() % 8]
    }

    /** Opens the Car Head Unit dashboard app (github.com/packerd658/potential-garbanzo, car-headunit). */
    private fun openDashboard() {
        val launch = packageManager.getLaunchIntentForPackage(DASHBOARD_PACKAGE)
        if (launch != null) startActivity(launch)
        else Toast.makeText(this, "The Car Head Unit dashboard app isn't installed", Toast.LENGTH_LONG).show()
    }

    companion object {
        private const val PREFS = "car_home"
        private const val KEY_KMH = "use-kmh"
        private const val REQ_LOCATION = 41
        private const val DASHBOARD_PACKAGE = "com.headunit.app"
        private val AMBER = Color.parseColor("#F5A623")
        private val GREEN = Color.parseColor("#4CD964")
        private val GREY = Color.parseColor("#6C727A")
        private val GREY_TEXT = Color.parseColor("#9AA0A8")
    }
}
