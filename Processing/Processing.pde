// Importa a biblioteca para comunicacao serial
import processing.serial.*;

Serial myPort; // Cria um objeto da classe Serial
String dataFromArduino; // String para armazenar os dados recebidos
float angle = 0;
float distance = 0;
// << CONTROLE O TAMANHO DO RADAR AQUI >>
// Um bom valor para começar é 450. Aumente ou diminua conforme desejar.
float radarRadius = 450; 

// Variaveis para a fonte
PFont font;

void setup() {
  // Define o tamanho da tela
  size(1920, 1080);

  // Carrega uma fonte (pode usar qualquer fonte instalada no seu sistema)
  font = createFont("Arial", 14);
  textFont(font);
  
  // --- IMPORTANTE: CONFIGURACAO DA PORTA SERIAL ---
  // Lista todas as portas seriais disponiveis no console
  printArray(Serial.list());

  // Modifique o numero no indice [X] para a porta COM correta do seu Arduino.
  // Ex: Se o Arduino estiver na COM3, e for o primeiro item da lista, use [0].
  String portName = Serial.list()[0];
  myPort = new Serial(this, portName, 9600);
  
  // Nao continua ate receber um caractere de nova linha (\n)
  myPort.bufferUntil('\n');
}

void draw() {
  // Efeito de Persistencia (Ghosting)
  // Em vez de limpar a tela, desenhamos um retangulo preto semi-transparente.
  // Isso faz com que os pontos antigos desvaneçam lentamente.
  noStroke();
  fill(0, 40); // O segundo valor (40) é a transparencia. Menor = rastro mais longo.
  rect(0, 0, width, height);

  // Desenha a interface do radar
  drawRadarInterface();

  // Desenha a linha que varre (o "ponteiro" do radar)
  drawRadarLine(angle);

  // Desenha o objeto detectado
  drawObject(angle, distance);

  // Exibe informacoes de texto
  drawTextInfo(angle, distance);
}

// Funcao que e chamada sempre que dados chegam pela serial
void serialEvent(Serial myPort) {
  // Le a string ate o caractere de nova linha
  dataFromArduino = myPort.readStringUntil('\n');

  // Se a string nao for nula
  if (dataFromArduino != null) {
    // Remove espacos em branco
    dataFromArduino = trim(dataFromArduino);

    // Separa a string em duas partes usando a virgula como delimitador
    String[] values = split(dataFromArduino, ',');

    // Se tivermos dois valores (angulo e distancia)
    if (values.length == 2) {
      // Converte os valores de String para float
      angle = float(values[0]);
      distance = float(values[1]);
    }
  }
}

// --- FUNCOES AUXILIARES DE DESENHO ---

void drawRadarInterface() {
  pushMatrix();
  // Posiciona a origem no centro inferior, ajustado para o tamanho do radar
  translate(width/2, height - 100); 
  stroke(0, 255, 0); // Cor verde
  noFill();
  strokeWeight(2);
  
  // Desenha os arcos do radar usando a variavel radarRadius
  arc(0, 0, radarRadius * 2, radarRadius * 2, PI, TWO_PI);
  arc(0, 0, radarRadius * 1.33, radarRadius * 1.33, PI, TWO_PI);
  arc(0, 0, radarRadius * 0.66, radarRadius * 0.66, PI, TWO_PI);
  
  // Desenha as linhas radiais usando a variavel radarRadius
  line(-radarRadius, 0, radarRadius, 0);
  line(0, 0, -radarRadius * cos(radians(30)), -radarRadius * sin(radians(30)));
  line(0, 0, -radarRadius * cos(radians(60)), -radarRadius * sin(radians(60)));
  line(0, 0, -radarRadius * cos(radians(90)), -radarRadius * sin(radians(90)));
  line(0, 0, -radarRadius * cos(radians(120)), -radarRadius * sin(radians(120)));
  line(0, 0, -radarRadius * cos(radians(150)), -radarRadius * sin(radians(150)));
  popMatrix();
}

void drawRadarLine(float ang) {
  pushMatrix();
  translate(width/2, height - 100);
  strokeWeight(3);
  stroke(0, 255, 0, 150); // Verde com transparencia
  
  // Converte o angulo para radianos e desenha a linha usando radarRadius
  float rad = radians(ang);
  line(0, 0, radarRadius * cos(rad), -radarRadius * sin(rad));
  popMatrix();
}

void drawObject(float ang, float dist) {
  pushMatrix();
  translate(width/2, height - 100);
  // Desenha um circulo em vez de um ponto para melhor visualizacao
  stroke(255, 0, 0); // Contorno vermelho
  fill(255, 100, 100); // Preenchimento vermelho claro
  
  // Mapeia a distancia (0-40cm) para o novo raio do radar
  float mappedDist = map(dist, 0, 40, 0, radarRadius);
  float rad = radians(ang);
  
  // Calcula a posicao (x, y) e desenha o circulo
  float x = mappedDist * cos(rad);
  float y = -mappedDist * sin(rad);
  ellipse(x, y, 10, 10); // Desenha um circulo de 10x10 pixels
  popMatrix();
}

void drawTextInfo(float ang, float dist) {
  fill(0, 255, 0);
  noStroke();
  textSize(16);
  text("Angulo: " + nfc(ang, 1) + "°", 20, 30);
  text("Distancia: " + nfc(dist, 1) + " cm", 20, 50);
  text("Status: Varrendo...", 20, 70);
}
