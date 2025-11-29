#include <Servo.h>

// Definicao dos pinos
#define trigPin 10 // Pino Trig do Sensor Ultrassonico conectado ao pino digital 10 do Arduino
#define echoPin 11 // Pino Echo do Sensor Ultrassonico conectado ao pino digital 11 do Arduino
#define ledPin 12  // Pino para o LED de feedback

Servo meuServo; // Cria um objeto servo para controlar o servomotor
int pos = 0;    // Variavel para armazenar a posicao do servo

// Variaveis para o calculo de distancia
long duracao;
int distanciaCm;

void setup() {
  // Configura a comunicacao serial para 9600 bps (Importante para a comunicacao com o Processing!)
  Serial.begin(9600);
  
  // Define os pinos do sensor ultrassonico
  pinMode(trigPin, OUTPUT);
  pinMode(echoPin, INPUT);

  // Define o pino do LED como saida
  pinMode(ledPin, OUTPUT);
  
  // Anexa o servo ao pino digital 9
  meuServo.attach(9);
  
  // Posiciona o servo em 90 graus na inicializacao
  meuServo.write(90);
  delay(2000); // Aguarda 2 segundos para estabilizar
}

void loop() {
  // Faz o servo girar de 0 a 180 graus
  for (pos = 0; pos <= 180; pos += 1) { 
    meuServo.write(pos); // Move o servo para a posicao 'pos'
    distanciaCm = calcularDistancia(); // Calcula a distancia
    enviarDadosSerial(pos, distanciaCm); // Envia os dados para o Processing
    delay(5); // Pequena pausa para a estabilizacao do servo
  }

  // Faz o servo girar de 180 a 0 graus
  for (pos = 180; pos >= 0; pos -= 1) { 
    meuServo.write(pos); // Move o servo para a posicao 'pos'
    distanciaCm = calcularDistancia(); // Calcula a distancia
    enviarDadosSerial(pos, distanciaCm); // Envia os dados para o Processing
    delay(5); // Pequena pausa para a estabilizacao do servo
  }
}

// Funcao para calcular a distancia usando o sensor ultrassonico HC-SR04
int calcularDistancia() {
  // Garante que o TrigPin esta LOW (limpeza)
  digitalWrite(trigPin, LOW);
  delayMicroseconds(2);
  
  // Define o TrigPin em HIGH por 10 microssegundos para iniciar o pulso
  digitalWrite(trigPin, HIGH);
  delayMicroseconds(10);
  digitalWrite(trigPin, LOW);

  // Mede a duracao do pulso no EchoPin com um timeout de 30ms para evitar bloqueios
  // Se nao houver eco, a funcao nao vai travar o programa por 1 segundo.
  duracao = pulseIn(echoPin, HIGH, 30000); // Timeout de 30000 microssegundos
  
  // Converte a duracao para distancia em centimetros (cm)
  // Formula: Distancia = (Duracao * Velocidade do Som (0.034 cm/us)) / 2
  distanciaCm = duracao / 58; 
  
  // Limita a distancia maxima a 40 cm (para visualizacao melhor no Processing)
  if (distanciaCm > 40) {
    distanciaCm = 40;
  }
  
  // Acende o LED se um objeto estiver perto (ex: a menos de 20 cm)
  if (distanciaCm < 20) {
    digitalWrite(ledPin, HIGH); // Acende o LED
  } else {
    digitalWrite(ledPin, LOW); // Apaga o LED
  }

  return distanciaCm;
}

// Funcao para enviar os dados para a serial no formato esperado (Angulo,Distancia\n)
void enviarDadosSerial(int angulo, int distancia) {
  // Envia o angulo (posicao do servo)
  Serial.print(angulo); 
  // Separador de dados
  Serial.print(","); 
  // Envia a distancia
  Serial.print(distancia); 
  // Envia uma nova linha para indicar o final do pacote de dados
  Serial.println(); 
}