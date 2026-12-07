
#include <WiFi.h>
#include <WebServer.h>

const char* ssid = "ESP32_19";
const char* password = "12345678";

const int IN1 = 25;
const int IN2 = 26;
const int IN3 = 27;
const int IN4 = 14;

const unsigned long STEP_TIME = 17;

unsigned long startTime = 0;
bool moving = false;

WebServer server(80);

const char page[] PROGMEM = R"rawliteral(
<!DOCTYPE html>
<html lang="ru">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>ESP32 Control</title>
<style>
body {
    background: #111827;
    color: white;
    font-family: Arial;
    text-align: center;
    max-width: 400px;
    margin: 60px auto;
    padding: 20px;
}
button {
    width: 100%;
    padding: 25px;
    margin: 10px 0;
    border: none;
    border-radius: 12px;
    color: white;
    font-size: 22px;
    cursor: pointer;
}
.forward { background: #2563eb; }
.stop { background: #b91c1c; }
</style>
</head>
<body>

<h1>ESP32 CONTROL</h1>
<p>Шаг перемещения</p>
<h1>1.0 cm</h1>

<button class="forward" onclick="fetch('/forward')">
    &#8593; Вперёд +1 см
</button>

<button class="stop" onclick="fetch('/stop')">
    STOP
</button>

</body>
</html>
)rawliteral";

void stopCar() {
    digitalWrite(IN1, LOW);
    digitalWrite(IN2, LOW);
    digitalWrite(IN3, LOW);
    digitalWrite(IN4, LOW);

    moving = false;
}

void forward() {
    if (moving) {
        server.send(409, "text/plain", "BUSY");
        return;
    }

    digitalWrite(IN1, HIGH);
    digitalWrite(IN2, LOW);
    digitalWrite(IN3, HIGH);
    digitalWrite(IN4, LOW);

    startTime = millis();
    moving = true;

    server.send(200, "text/plain", "OK");
}

void setup() {
    Serial.begin(115200);

    pinMode(IN1, OUTPUT);
    pinMode(IN2, OUTPUT);
    pinMode(IN3, OUTPUT);
    pinMode(IN4, OUTPUT);

    stopCar();

    WiFi.softAP(ssid, password);

    Serial.println(WiFi.softAPIP());

    server.on("/", []() {
        server.send(200, "text/html", page);
    });

    server.on("/forward", forward);

    server.on("/stop", []() {
        stopCar();
        server.send(200, "text/plain", "OK");
    });

    server.begin();
}

void loop() {
    server.handleClient();

    if (moving && millis() - startTime >= STEP_TIME) {
        stopCar();
    }
}
