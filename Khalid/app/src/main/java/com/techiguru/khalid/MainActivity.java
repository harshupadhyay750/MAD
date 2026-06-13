package com.techiguru.khalid;

import android.app.SearchManager;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.SharedPreferences;
import android.hardware.camera2.CameraAccessException;
import android.hardware.camera2.CameraManager;
import android.net.Uri;
import android.os.BatteryManager;
import android.os.Bundle;
import android.provider.MediaStore;
import android.speech.RecognizerIntent;
import android.speech.tts.TextToSpeech;
import android.view.animation.Animation;
import android.view.animation.ScaleAnimation;
import android.widget.ImageView;
import android.widget.TextView;
import android.widget.Toast;

import androidx.activity.EdgeToEdge;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.graphics.Insets;
import androidx.core.splashscreen.SplashScreen;
import androidx.core.view.ViewCompat;
import androidx.core.view.WindowInsetsCompat;

import com.google.android.material.button.MaterialButton;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.Locale;

public class MainActivity extends AppCompatActivity {

    private ImageView ivSpeak;
    private TextView tvResult, tvGreeting;
    private TextToSpeech tts;
    private ActivityResultLauncher<Intent> speechResultLauncher;
    private SharedPreferences prefs;
    private String userGender;
    private MaterialButton btnLogoutUi;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        SplashScreen.installSplashScreen(this);
        super.onCreate(savedInstanceState);

        prefs = getSharedPreferences("UserPrefs", MODE_PRIVATE);
        if (!prefs.getBoolean("isLoggedIn", false)) {
            startActivity(new Intent(this, LoginActivity.class));
            finish();
            return;
        }

        userGender = prefs.getString("gender", "Male");

        EdgeToEdge.enable(this);
        setContentView(R.layout.activity_main);

        initViews();
        updateGreeting();
        initTextToSpeech();
        initSpeechLauncher();

        ivSpeak.setOnClickListener(v -> {
            startPulseAnimation();
            startVoiceRecognition();
        });

        btnLogoutUi.setOnClickListener(v -> performLogout());

        ViewCompat.setOnApplyWindowInsetsListener(findViewById(R.id.main), (v, insets) -> {
            Insets systemBars = insets.getInsets(WindowInsetsCompat.Type.systemBars());
            v.setPadding(systemBars.left, systemBars.top, systemBars.right, systemBars.bottom);
            return insets;
        });
    }

    private void initViews() {
        ivSpeak = findViewById(R.id.iv_speak);
        tvResult = findViewById(R.id.tv_result);
        tvGreeting = findViewById(R.id.tv_greeting);
        btnLogoutUi = findViewById(R.id.btn_logout_ui);
    }

    private void updateGreeting() {
        String title = userGender.equalsIgnoreCase("Male") ? "Sir" : "Ma'am";
        tvGreeting.setText(String.format("Hello %s, I'm Khalid,\nyour AI Assistant", title));
    }

    private void initTextToSpeech() {
        tts = new TextToSpeech(this, status -> {
            if (status == TextToSpeech.SUCCESS) {
                tts.setLanguage(Locale.US);
                String title = userGender.equalsIgnoreCase("Male") ? "Sir" : "Ma'am";
                speak("Hello " + title + ", I am Khalid, your A I assistant. How can I help you today?");
            }
        });
    }

    private void initSpeechLauncher() {
        speechResultLauncher = registerForActivityResult(
                new ActivityResultContracts.StartActivityForResult(),
                result -> {
                    stopPulseAnimation();
                    if (result.getResultCode() == RESULT_OK && result.getData() != null) {
                        ArrayList<String> matches = result.getData().getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS);
                        if (matches != null && !matches.isEmpty()) {
                            processCommand(matches.get(0));
                        }
                    }
                }
        );
    }

    private void startVoiceRecognition() {
        Intent intent = new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH);
        intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM);
        intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE, Locale.getDefault());
        intent.putExtra(RecognizerIntent.EXTRA_PROMPT, "I'm listening...");
        try {
            speechResultLauncher.launch(intent);
        } catch (Exception e) {
            Toast.makeText(this, "Speech recognition not available", Toast.LENGTH_SHORT).show();
            stopPulseAnimation();
        }
    }

    private void processCommand(String command) {
        command = command.toLowerCase().trim();
        tvResult.setText(command);

        if (command.contains("logout")) {
            performLogout();
        } else if (command.contains("open camera")) {
            speak("Opening camera");
            startActivity(new Intent(MediaStore.ACTION_IMAGE_CAPTURE));
        } else if (command.contains("flashlight")) {
            toggleFlashlight(command.contains("on"));
        } else if (command.contains("battery")) {
            checkBattery();
        } else if (command.contains("time")) {
            String time = new SimpleDateFormat("hh:mm a", Locale.getDefault()).format(new Date());
            speak("The time is " + time);
        } else if (command.contains("play music") || command.contains("play song")) {
            speak("Launching your music player");
            startActivity(new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_APP_MUSIC));
        } else if (command.contains("open youtube")) {
            speak("Starting YouTube");
            startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse("https://www.youtube.com")));
        } else if (command.contains("search for") || command.contains("google")) {
            String query = command.replace("search for", "").replace("google", "").trim();
            speak("Searching Google for " + query);
            startActivity(new Intent(Intent.ACTION_WEB_SEARCH).putExtra(SearchManager.QUERY, query));
        } else if (command.contains("hello") || command.contains("hi")) {
            String title = userGender.equalsIgnoreCase("Male") ? "Sir" : "Ma'am";
            speak("Hello " + title + "! How can I assist you today?");
        } else if (command.contains("open whatsapp")) {
            openApp("com.whatsapp", "WhatsApp");
        } else if (command.contains("open instagram") || command.contains("open insta")) {
            openApp("com.instagram.android", "Instagram");
        } else if (command.contains("open facebook") || command.contains("open fb")) {
            openApp("com.facebook.katana", "Facebook");
        } else if (command.contains("open twitter") || command.contains("open x")) {
            openApp("com.twitter.android", "Twitter");
        } else if (command.contains("open snapchat") || command.contains("open snap")) {
            openApp("com.snapchat.android", "Snapchat");
        } else if (command.contains("open telegram")) {
            openApp("org.telegram.messenger", "Telegram");
        } else if (command.contains("open calculator")) {
            openApp("com.android.calculator2", "Calculator");
        } else {
            speak("I heard: " + command + ". Should I share this?");
            Intent share = new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, command);
            startActivity(Intent.createChooser(share, "Share via"));
        }
    }

    private void openApp(String packageName, String appName) {
        Intent intent = getPackageManager().getLaunchIntentForPackage(packageName);
        if (intent != null) {
            speak("Opening " + appName);
            startActivity(intent);
        } else {
            speak("Sorry " + (userGender.equalsIgnoreCase("Male") ? "Sir" : "Ma'am") + ", " + appName + " is not installed on your device.");
            try {
                startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=" + packageName)));
            } catch (Exception e) {
                startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=" + packageName)));
            }
        }
    }

    private void performLogout() {
        speak("Logging you out. Goodbye!");
        prefs.edit().putBoolean("isLoggedIn", false).apply();
        startActivity(new Intent(this, LoginActivity.class));
        finish();
    }

    private void toggleFlashlight(boolean turnOn) {
        CameraManager cameraManager = (CameraManager) getSystemService(Context.CAMERA_SERVICE);
        try {
            String cameraId = cameraManager.getCameraIdList()[0];
            cameraManager.setTorchMode(cameraId, turnOn);
            speak("Flashlight turned " + (turnOn ? "on" : "off"));
        } catch (CameraAccessException | ArrayIndexOutOfBoundsException e) {
            speak("Sorry, I cannot control the flashlight on this device.");
        }
    }

    private void checkBattery() {
        IntentFilter ifilter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
        Intent batteryStatus = registerReceiver(null, ifilter);
        int level = batteryStatus != null ? batteryStatus.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) : -1;
        int scale = batteryStatus != null ? batteryStatus.getIntExtra(BatteryManager.EXTRA_SCALE, -1) : -1;
        int batteryPct = (int) (level * 100 / (float) scale);
        speak("Your battery level is at " + batteryPct + " percent.");
    }

    private void startPulseAnimation() {
        ScaleAnimation pulse = new ScaleAnimation(1.0f, 1.1f, 1.0f, 1.1f,
                Animation.RELATIVE_TO_SELF, 0.5f, Animation.RELATIVE_TO_SELF, 0.5f);
        pulse.setDuration(500);
        pulse.setRepeatMode(Animation.REVERSE);
        pulse.setRepeatCount(Animation.INFINITE);
        ivSpeak.startAnimation(pulse);
    }

    private void stopPulseAnimation() {
        ivSpeak.clearAnimation();
    }

    private void speak(String text) {
        if (tts != null) tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, null);
    }

    @Override
    protected void onDestroy() {
        if (tts != null) {
            tts.stop();
            tts.shutdown();
        }
        super.onDestroy();
    }
}