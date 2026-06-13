package com.techiguru.fitmylife;

import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Bundle;
import android.widget.Button;
import android.widget.EditText;
import android.widget.TextView;
import android.widget.Toast;

import androidx.activity.EdgeToEdge;
import androidx.appcompat.app.AppCompatActivity;

public class LoginActivity extends AppCompatActivity {
    EditText et_emailId, et_password;
    TextView tv_createAccount, tv_forgetPassword;
    Button bt_login;
    SharedPreferences sp;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        EdgeToEdge.enable(this);
        setContentView(R.layout.activity_login);

        sp = getSharedPreferences("mypref", 0);

        et_emailId = findViewById(R.id.et_emailId);
        et_password = findViewById(R.id.et_password);
        bt_login = findViewById(R.id.bt_login);
        tv_createAccount = findViewById(R.id.tv_createAccount);
        tv_forgetPassword = findViewById(R.id.tv_forgetPassword);

        tv_forgetPassword.setOnClickListener(v -> {
            Intent intent = new Intent(LoginActivity.this, forgot_password.class);
            startActivity(intent);
        });

        tv_createAccount.setOnClickListener(v -> {
            Intent register = new Intent(LoginActivity.this, RegisterActivity.class);
            startActivity(register);
            finish();
        });

        bt_login.setOnClickListener(v -> {
            String email = et_emailId.getText().toString();
            String password = et_password.getText().toString();

            String registeredEmail = sp.getString("email", "");
            String registeredPassword = sp.getString("password", "");

            if (email.isEmpty() || password.isEmpty()) {
                Toast.makeText(LoginActivity.this, "Please fill all fields", Toast.LENGTH_SHORT).show();
            } else if (email.equals(registeredEmail) && password.equals(registeredPassword)) {
                Toast.makeText(LoginActivity.this, "Login Successful", Toast.LENGTH_SHORT).show();
                Intent main = new Intent(LoginActivity.this, MainActivity.class);
                startActivity(main);
                finish();
            } else {
                Toast.makeText(LoginActivity.this, "Invalid credentials", Toast.LENGTH_SHORT).show();
            }
        });
    }
}
