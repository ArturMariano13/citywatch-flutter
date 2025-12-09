# 🏙️ CityWatch - Monitoramento Urbano Colaborativo

**CityWatch** é uma aplicação móvel desenvolvida em Flutter que empodera cidadãos a monitorar e reportar problemas na infraestrutura urbana (como buracos, falta de iluminação ou lixo acumulado). O projeto utiliza geolocalização, mapas interativos e inteligência artificial para categorizar ocorrências.

> Projeto desenvolvido para a disciplina de **Tecnologias de Desenvolvimento Mobile** (8º Semestre - Ciência da Computação).

---

## 📱 Funcionalidades

* **🔐 Autenticação Segura:** Login e cadastro de usuários via **Firebase Authentication**.
* **🗺️ Mapa Interativo:** Visualização de todas as ocorrências registradas em um mapa (Google Maps).
* **📍 Geolocalização:** Captura automática das coordenadas GPS do usuário ao reportar um problema.
* **📸 Upload de Imagens:** Envio de fotos da ocorrência para o **Firebase Storage** (Câmera ou Galeria).
* **🤖 Inteligência Artificial:** Integração com **Google ML Kit** para análise automática da imagem e geração de *tags* (rótulos) descritivos.
* **📝 Gestão de Ocorrências (CRUD):**
    * **C**riar novos reportes.
    * **L**istar e visualizar detalhes (com suporte a edição).
    * **A**tualizar informações de reportes criados pelo usuário.
    * **E**xcluir ocorrências próprias.

---

## 🛠️ Tecnologias Utilizadas

* **Linguagem:** Dart
* **Framework:** Flutter
* **Backend (BaaS):** Google Firebase
    * *Authentication* (Gestão de Usuários)
    * *Cloud Firestore* (Banco de Dados NoSQL)
    * *Cloud Storage* (Armazenamento de Imagens)
* **APIs e Plugins:**
    * `Maps_flutter`: Renderização de mapas.
    * `geolocator`: Acesso ao GPS.
    * `image_picker`: Acesso à câmera e galeria.
    * `google_mlkit_image_labeling`: Machine Learning *on-device*.


---

## 🚀 Como Executar o Projeto

### Pré-requisitos
* [Flutter SDK](https://flutter.dev/docs/get-started/install) instalado.
* Emulador Android ou Dispositivo Físico configurado.
* Conta no Firebase e Google Cloud Platform.

### Passo a Passo

1.  **Clone o repositório:**
    ```bash
    git clone [https://github.com/seu-usuario/citywatch.git](https://github.com/seu-usuario/citywatch.git)
    cd citywatch
    ```

2.  **Instale as dependências:**
    ```bash
    flutter pub get
    ```

3.  **Configuração do Firebase (Android):**
    * Crie um projeto no [Firebase Console](https://console.firebase.google.com/).
    * Adicione um app Android com o pacote `com.example.projeto20252firebase` (ou o que estiver no seu `AndroidManifest.xml`).
    * Baixe o arquivo `google-services.json`.
    * Coloque o arquivo em: `android/app/google-services.json`.

4.  **Configuração do Google Maps:**
    * Gere uma **API Key** no Google Cloud Platform habilitando o "Maps SDK for Android".
    * Adicione a chave no arquivo `android/app/src/main/AndroidManifest.xml`:
        ```xml
        <meta-data android:name="com.google.android.geo.API_KEY"
                   android:value="SUA_CHAVE_AQUI"/>
        ```

5.  **Execute o App:**
    ```bash
    flutter run
    ```

---

## 🛡️ Licença

Este projeto é de uso acadêmico.

**Desenvolvedor:** Artur Mariano da Silva