// --- CÓDIGO DE TESTE SIMPLES PARA O SENSOR HC-SR04 ---

#define trigPin 10
#define echoPin 11
#define ledPin 12

void setup() {
  // Inicia a comunicação serial para vermos os resultados no computador
  Serial.begin(9600); 
  
  // Define os pinos
  pinMode(trigPin, OUTPUT);
  pinMode(echoPin, INPUT);
  pinMode(ledPin, OUTPUT);
  
  Serial.println("--- Teste do Sensor Ultrassonico ---");
}

void loop() {
  long duracao, distanciaCm;

  // Dispara o pulso do sensor
  digitalWrite(trigPin, LOW);
  delayMicroseconds(2);
  digitalWrite(trigPin, HIGH);
  delayMicroseconds(10);
  digitalWrite(trigPin, LOW);

  // Mede o tempo de retorno do eco com timeout
  duracao = pulseIn(echoPin, HIGH, 30000);

  // Calcula a distância
  distanciaCm = duracao / 58;

  // Mostra a distância no Serial Monitor
  Serial.print("Distancia: ");
  Serial.print(distanciaCm);
  Serial.println(" cm");

  // Acende o LED se um objeto estiver a menos de 20cm
  if (distanciaCm > 0 && distanciaCm < 20) {
    digitalWrite(ledPin, HIGH); // Acende o LED
  } else {
    digitalWrite(ledPin, LOW);  // Apaga o LED
  }

  // Espera meio segundo antes da próxima medição
  delay(500); 
}
