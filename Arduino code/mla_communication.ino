int dirPin = 3;
int stepPin = 2;
int eorPin = 4;
int endPin = 6;
char inicio = 'A';
char final = 'Z';
char reset = 'R'; // orden de que se vaya al inicio
char connection = 'H';
float pausa = 500000; //vamos a establecer que en cada paso se realiza cada 2*pausa/velocidad --> VELOCIDAD: 1 - 4000 (1 steps/s - 4000 steps/s)
String code = "";
int velocidadRegreso = 3000;
int velocidadRetroceso = 250;
boolean setUp = true;

void setup() {
  pinMode(stepPin, OUTPUT);
  pinMode(dirPin, OUTPUT);
  pinMode(eorPin, INPUT);
  pinMode(endPin, INPUT);
  Serial.begin(9600); // opens serial port, sets data rate to 9600 bps
}

void loop() { // formato del mensaje: A_int(numPasos)_int(velocidad)_char(direccion)_Z
  if (setUp == true) {
    Serial.println("H");
  }

  
  if (Serial.available() > 0) {
    boolean mensajeCompletado = false; //indica cuando llega el teminador final
    boolean goToStart = false;
    boolean error = false;
    String motivo = "";
    int pasosCompletados = 0;
    
    //Serial.println("Creo un contenedor vacío nuevo");

    while (Serial.available() > 0 && mensajeCompletado == false && goToStart == false){
      //Serial.println("Llegan datos");
      char data = Serial.read();

      if (data == inicio){
        //Serial.print("Se empieza a leer (rechazo datos anteriores): se ha recibido ");
        //Serial.println(data);
        code = ""; // creamos un String vacío
        //Serial.println("Limpio contenedor a almacenar código");

      } else if (data == final) {
        //Serial.print("Se termina de leer (mensaje completo): se ha recibido ");
        //Serial.println(data);
        mensajeCompletado = true; // se sale del bucle

      } else if (data == reset)  {
        //Serial.println("Orden de volver al inicio");
        goToStart = true;
      } else if (data == connection)  {
        Serial.println("OK");
        setUp = false;
      } else {
        //Serial.println("Leo");
        code += data; //mientras no llega el terminador, sigue leyendo y almacena en el string
      }
    }
    
    if (mensajeCompletado == true) {
      int numPasos; // Si se pone un número mayor que 32768 que es el límite de integer no se detecta el error, no hay que poner números por encima del límite
      int velocidad; // Más 32768 también
      char direccion;
            
      sscanf(code.c_str(), "%*c%d_%d_%c_", &numPasos, &velocidad, &direccion);
      // la A y la Z no las almacenta en la variable: el string a capturar será _numPasos_velocidad_direccion_
      //%*c leerá un caracter y pasará de él: _
      //%d_ leerá y almacenará antes de la barra baja en numPasos los numero de pasos en int
      //%d_ leerá y almacenará antes de la barra baja la velocidaden un int
      //%c_ leerá y almacenará antes de la barra baja la dirección en un char

      //Hacer algo con las variables obtenidas
      // Serial.print("Número de pasos: ");
      // Serial.println(numPasos);
      // Serial.print("Velocidad: ");
      // Serial.println(velocidad);
      // Serial.print("Direccion: ");
      // Serial.println(direccion);
      if (numPasos>30000) {
        motivo = "Steps number over limit";
        error = true;
        numPasos = 0;
      }
      if (velocidad>4500) {
        motivo = "Steps/s over limit";
        error = true;
        numPasos = 0;
        velocidad = 1;
      }
      switch(direccion) {//si la direccion es correcta el motor se mueve
        
        case 'f':
        digitalWrite(dirPin, HIGH);
        break;

        case 'b':
        digitalWrite(dirPin, LOW);
        break;

        default:
        motivo = "Dirección incorrecta";
        error = true;
        numPasos = 0;
        break;
      }

      int edgeDelay = pausa/velocidad;
      for (int i = 0; i < numPasos; i++) { 
        if (digitalRead(endPin) == HIGH) {
          motivo = "Motor at end. Please go to origin";
          error = true;
          numPasos = 0;
          break;
        }    
        digitalWrite(stepPin, HIGH);
        delayMicroseconds(2*edgeDelay); //Max 4.500 vel o por ahi
        digitalWrite(stepPin, LOW);
        // delayMicroseconds(1);
        pasosCompletados++;
        if (digitalRead(eorPin) == HIGH) {
          Serial.println("Pin EOR HIGH");
          if (direccion == 'b') {
            motivo = "Motor at origin";
            error = true;
            numPasos = 0;
            goToStart = true; //Para hacer que se ponga en el origen
          }
        }
      }
    }
    
    if (goToStart == true) {
      int pasosAOrigen = 0;
      int pasosRetrocedidos = 0;
      int goToStartDelay = pausa/velocidadRegreso;
      digitalWrite(dirPin,LOW);
      while (digitalRead(eorPin) == LOW && error==false) {     
        digitalWrite(stepPin, HIGH);
        delayMicroseconds(goToStartDelay);
        digitalWrite(stepPin, LOW);
        delayMicroseconds(goToStartDelay);
        pasosAOrigen++;
        if (pasosAOrigen>30000) {
          motivo = "Optic sensor not working";
          error=true;
        }
      }
      
      digitalWrite(dirPin, HIGH);
      delayMicroseconds(100);
      int placeInStartDelay = pausa/velocidadRetroceso;
      while (digitalRead(eorPin) == HIGH) {
        digitalWrite(stepPin, HIGH);
        delayMicroseconds(placeInStartDelay);
        digitalWrite(stepPin, LOW);
        delayMicroseconds(placeInStartDelay);
        pasosRetrocedidos++;
        if (pasosRetrocedidos>100) {
          motivo = "Cannot find origin";
          error=true;
          break;
        }
      }
      pasosCompletados = pasosCompletados + pasosAOrigen - pasosRetrocedidos;
      String aOrigen = (String) pasosAOrigen;
      String retrocedidos = (String) pasosRetrocedidos;
      Serial.println("Pasos para volver al origen: "+aOrigen);
      Serial.println("Pasos para ponerse al punto se salida: "+retrocedidos);
    }
    
    if (error == true) {
      String pasos = (String) pasosCompletados;
      Serial.println(pasos+"ERROR: "+motivo);
      return;
    }
    
    if (mensajeCompletado == true || goToStart == true) {
      String pasos = (String) pasosCompletados;      
      Serial.println(pasos+"OK");
    }
  }
}
   
