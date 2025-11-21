# Zoolito

## IMPORTANTE:

Se debe verificar que tanto el dispositivo movil como el PC esten conectados a la misma red WiFi, ademas en los archivos "api_service" y "auth_service" localizados en lib/api, cambiar las lineas 6 de ambos archivos a la IP correspondiente de su PC.

Para revisar su IP puede ejecutar el siguiente comando en la consola:

`ipconfig`

Luego para instalar la aplicacion en el dispositivo movil debe tenerlo conectado al PC atraves de USB y activar las opciones de desarrollador y la depuracion USB. Luego ejecutar los siguientes comandos:

`flutter clean`

`flutter pub get`

`flutter run`