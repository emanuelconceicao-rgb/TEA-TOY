#include <PINS_JC4827W543.h>

#define RXD2 18
#define TXD2 17

HardwareSerial uartTela(2);

String temaAtual = "ANIMAIS";
int botaoAtual = 1;

const char* animais[5] = {
  "LEAO",
  "MACACO",
  "ELEFANTE",
  "GATO",
  "CACHORRO"
};

const char* cores[5] = {
  "VERMELHO",
  "AZUL",
  "VERDE",
  "AMARELO",
  "ROXO"
};

const char* numeros[5] = {
  "UM",
  "DOIS",
  "TRES",
  "QUATRO",
  "CINCO"
};

const char* profissoes[5] = {
  "MEDICO",
  "BOMBEIRO",
  "POLICIAL",
  "PROFESSOR",
  "GARI"
};

const char* vogais[5] = {
  "A",
  "E",
  "I",
  "O",
  "U"
};

void textoBold(const String& txt, int x, int y)
{
  gfx->setCursor(x, y);
  gfx->print(txt);

  gfx->setCursor(x + 1, y);
  gfx->print(txt);

  gfx->setCursor(x, y + 1);
  gfx->print(txt);
}

uint16_t corTema(String tema)
{
  tema.toLowerCase();

  if (tema == "animais")
    return RGB565_GREEN;

  if (tema == "cores")
    return RGB565_BLUE;

  if (tema == "numeros")
    return RGB565_RED;

  if (tema == "profissao")
    return RGB565_ORANGE;

  if (tema == "vogais")
    return RGB565_MAGENTA;

  return RGB565_CYAN;
}

const char** obterLista()
{
  String t = temaAtual;
  t.toLowerCase();

  if (t == "animais")
    return animais;

  if (t == "cores")
    return cores;

  if (t == "numeros")
    return numeros;

  if (t == "profissao")
    return profissoes;

  if (t == "vogais")
    return vogais;

  return animais;
}

void desenharCabecalho()
{
  uint16_t cor = corTema(temaAtual);

  gfx->fillRect(
      0,
      0,
      gfx->width(),
      45,
      cor);

  gfx->setTextColor(RGB565_WHITE);
  gfx->setTextSize(2);

  textoBold(
      temaAtual,
      10,
      12);
}

void desenharOpcoes()
{
  const char** lista = obterLista();

  int largura = 96;

  for (int i = 0; i < 5; i++)
  {
    int x = i * largura;

    bool selecionado =
        ((i + 1) == botaoAtual);

    uint16_t fundo;
    uint16_t texto;

    String t = temaAtual;
    t.toLowerCase();

    if (t == "cores")
    {
      switch (i)
      {
        case 0: // Vermelho
          fundo = RGB565_RED;
          texto = RGB565_WHITE;
          break;

        case 1: // Azul
          fundo = RGB565_BLUE;
          texto = RGB565_WHITE;
          break;

        case 2: // Verde
          fundo = RGB565_GREEN;
          texto = RGB565_WHITE;
          break;

        case 3: // Amarelo
          fundo = RGB565_YELLOW;
          texto = RGB565_BLACK;
          break;

        case 4: // Roxo
          fundo = RGB565_MAGENTA;
          texto = RGB565_WHITE;
          break;
      }
    }
    else
    {
      
      fundo =
          selecionado
              ? RGB565_BLUE
              : RGB565_DARKGREY;

      texto =
          selecionado
              ? RGB565_YELLOW
              : RGB565_WHITE;
    }

    gfx->fillRoundRect(
        x + 2,
        50,
        largura - 4,
        220,
        14,
        fundo);

    if (selecionado)
    {
      gfx->drawRoundRect(
          x,
          47,
          largura,
          226,
          14,
          RGB565_YELLOW);

      gfx->drawRoundRect(
          x + 1,
          48,
          largura - 2,
          224,
          14,
          RGB565_WHITE);

      gfx->drawRoundRect(
          x + 2,
          49,
          largura - 4,
          222,
          14,
          RGB565_WHITE);
    }

    gfx->setTextColor(texto);

    String nome = lista[i];

    gfx->setTextSize(2);

    if (nome.length() > 9)
    {
      nome = nome.substring(0, 9);
    }

    textoBold(
        nome,
        x + 5,
        110);

    gfx->setTextSize(5);

    textoBold(
        String(i + 1),
        x + 28,
        195);
  }
}

void desenharTela()
{
  gfx->fillScreen(RGB565_CYAN);

  desenharCabecalho();

  desenharOpcoes();
}

void processarMensagem(String msg)
{

  if (msg.startsWith("TEMA|"))
{
    temaAtual = msg.substring(5);

    temaAtual.toUpperCase();

    botaoAtual = 1;

    desenharTela();

    return;
}

  msg.trim();

  int p1 = msg.indexOf('|');

  if (p1 < 0)
    return;

  int p2 =
      msg.indexOf('|', p1 + 1);

  if (p2 < 0)
    return;

  temaAtual =
      msg.substring(
          0,
          p1);

  botaoAtual =
      msg.substring(
             p1 + 1,
             p2)
          .toInt();

  if (botaoAtual < 1)
    botaoAtual = 1;

  if (botaoAtual > 5)
    botaoAtual = 5;

  temaAtual.toUpperCase();

  Serial.println("UART:");
  Serial.println(msg);

  desenharTela();
}

void telaInicial()
{
  gfx->fillScreen(RGB565_BLUE);

  gfx->setTextColor(RGB565_WHITE);

  gfx->setTextSize(8);

  gfx->setCursor(70, 70);
  gfx->println("TEA TOY");

  gfx->setTextSize(2);

  gfx->setCursor(40, 150);
  gfx->println("INOVAR PARA EDUCAR");

  gfx->setCursor(40, 180);
  gfx->println("CRIAR PARA INCLUIR");

  gfx->setTextSize(2);

  gfx->setTextColor(RGB565_RED);
  gfx->setCursor(300, 250);
  gfx->println("KEVINS'S TECH");
}

void setup()
{
  Serial.begin(115200);

  uartTela.begin(
      115200,
      SERIAL_8N1,
      RXD2,
      TXD2);

#ifdef GFX_BL
  pinMode(GFX_BL, OUTPUT);
  digitalWrite(GFX_BL, HIGH);
#endif

  if (!gfx->begin())
  {
    Serial.println("Falha display");

    while (true)
    {
      delay(100);
    }
  }

  telaInicial();
}

void loop()
{
  if (uartTela.available())
  {
    String linha =
        uartTela.readStringUntil('\n');

    processarMensagem(linha);
  }
}