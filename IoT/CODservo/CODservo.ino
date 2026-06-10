#include <WiFi.h>

#include <HTTPClient.h>
#include <ArduinoJson.h>

// --- CONFIGURAÇÕES DO QR CODE / IDENTIFICAÇÃO ---
const char* BRINQUEDO_ID = "TEA-TOY-001"; // ID único que estará no adesivo de QR Code

// --- CONFIGURAÇÕES DE REDE ---
const char* ssid = "brisa-Elena";
const char* password = "rcd6gbdp";
const String serverPath = "http://192.168.0.16:3000/api"; 

// --- HARDWARE ---
const int pinosLeds[] = {22,	18,	23,	21,	19};    // 5 LEDs
//14,26,27,13,12
const int pinosBotoes[] = {27,4,14,	26,	15};  // 5 Botões
bool estadoAnteriorBotoes[] = {HIGH, HIGH, HIGH, HIGH, HIGH};

String tela ="nada";
String temaAtual = "carregando...";
unsigned long ultimaAtualizacao = 0;

void setup() {
  Serial.begin(115200);
  Serial2.begin(115200, SERIAL_8N1, 16, 17);

  // Inicializa 5 LEDs e 5 Botões
  for (int i = 0; i < 5; i++) {
    pinMode(pinosLeds[i], OUTPUT);
    pinMode(pinosBotoes[i], INPUT_PULLUP);
    digitalWrite(pinosLeds[i], LOW);
  }
  Serial.print("Conectando ao WiFi");
  WiFi.begin(ssid, password);
  unsigned long tempoTentativa = millis();
  while (WiFi.status() != WL_CONNECTED && millis() - tempoTentativa <10000) {
    delay(500);
    Serial.print(".");
  }
  if(WiFi.status()==WL_CONNECTED){
  Serial.println("\nESP32 Conectado!");
  atualizarTema();
  Serial2.println("TEMA|"+temaAtual);
  }else{
    Serial.println("\nWIFI nao encontrado. Modo offiline ativo, tema cores: ");
    temaAtual = "cores";
  }
}

void atualizarTema() {
  if (WiFi.status() == WL_CONNECTED) {

    HTTPClient http;
    http.begin(serverPath + "/config");

    int httpCode = http.GET();

    if (httpCode > 0) {

      StaticJsonDocument<200> doc;
      String payload = http.getString();

      if (deserializeJson(doc, payload) == DeserializationError::Ok) {

        String temaNovo = doc["tema_atual"].as<String>();

        temaNovo.trim();
        temaNovo.toLowerCase();

        String temaAntigo = temaAtual;
        temaAntigo.trim();
        temaAntigo.toLowerCase();

        if (temaNovo != temaAntigo) {

          temaAtual = temaNovo;

          Serial.println();
          Serial.println("================================");
          Serial.println("NOVO TEMA RECEBIDO DA API");
          Serial.println("Tema: " + temaAtual);
          Serial.println("================================");

          // Envia imediatamente para a tela
          Serial2.println("TEMA|" + temaAtual);

          Serial.println("UART -> TEMA|" + temaAtual);
        }
      }
      else {
        Serial.println("Erro ao interpretar JSON da API");
      }
    }
    else {
      Serial.printf("Erro HTTP: %d\n", httpCode);
    }

    http.end();
  }
}

void enviarInteracao(int idBotao) {
  if(WiFi.status()!= WL_CONNECTED){
    Serial.println("Sem conexao. Sem interacao com a API");
  }
  if (WiFi.status() == WL_CONNECTED) {
    HTTPClient http;
    http.begin(serverPath + "/report");
    http.addHeader("Content-Type", "application/json");

    StaticJsonDocument<200> doc;
    doc["idBrinquedo"] = BRINQUEDO_ID; // Envia o ID do QR Code
    doc["botao_pressionado"] = idBotao;
    doc["tema_ativo"] = temaAtual;
    doc["tela"] = tela;

    String json;
    serializeJson(doc, json);
    
    int httpResponseCode = http.POST(json);
    if (httpResponseCode > 0) {
      Serial.printf("Relatório enviado (Botão %d). Status: %d\n", idBotao, httpResponseCode);
    }
    http.end();
  }
}

void processarEscolha(int botao) {
  String uartMsg =
    temaAtual + "|" +
    String(botao) + "|" +
    tela;

Serial2.println(uartMsg);
  temaAtual.trim();
  String temaLog = temaAtual;
  temaLog.toLowerCase();

  Serial.println("\n>>> INTERAÇÃO NO BRINQUEDO: " + String(BRINQUEDO_ID) + " <<<");
  Serial.println("Botão: " + String(botao));
  
  // Lógica de Feedback baseada no Tema (Expandida para 5 botões)
  if (temaLog == "animais") {
    const char* animais[] = {"ABELHA", "ELEFANTE", "IGUANA", "ONÇA", "URSO"};
    Serial.println("TELA: " + String(animais[botao-1]));
    tela=animais[botao-1];
  } 
  else if (temaLog == "cores") {
    const char* cores[] = {"VERMELHO", "AZUL", "VERDE", "AMARELO", "ROXO"};
    Serial.println("TELA: " + String(cores[botao-1]));
    tela=cores[botao-1];
  }
  else if (temaLog == "vogais") {
    const char* vogais[] = {"A", "E", "I", "O", "U"};
    Serial.println("TELA: " + String(vogais[botao-1]));
    tela=vogais[botao-1];
  }
  else if (temaLog == "numeros") {
    const char* numeros[] = {"1", "2", "3", "4", "5"};
    Serial.println("TELA: " + String(numeros[botao-1]));
    tela=numeros[botao-1];
  }
  else if (temaLog == "profissao") {
    const char* profissao[] = {"MEDICO", "BOMBEIRO", "POLICIAL", "PROFESSOR", "GARI"};
    Serial.println("TELA: " + String(profissao[botao-1]));
    tela=profissao[botao-1];
  }

  // Feedback visual no LED correspondente
  digitalWrite(pinosLeds[botao-1], HIGH);
  delay(300);
  digitalWrite(pinosLeds[botao-1], LOW);
  
  enviarInteracao(botao);
}

void loop() {
  // Sincroniza tema a cada 5 segundos para não sobrecarregar a rede
  if (millis() - ultimaAtualizacao > 5000) {
    atualizarTema();
    ultimaAtualizacao = millis();
  }

  // Leitura dos 5 botões
  for (int i = 0; i < 5; i++) {
    bool estado = digitalRead(pinosBotoes[i]);
    // Detecta a borda de descida (quando aperta o botão)
    if (estado == LOW && estadoAnteriorBotoes[i] == HIGH) {
      processarEscolha(i + 1);
      delay(250); // Debounce para evitar cliques duplos
    }
    estadoAnteriorBotoes[i] = estado;
  }
}