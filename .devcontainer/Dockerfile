# Dev container for Flutter and Firebase development
# Based on Cirrus CI's flutter image and Node.js for Firebase CLI

FROM cirrusci/flutter:stable

# install firebase-tools globally
RUN flutter doctor
RUN apt-get update && apt-get install -y curl unzip git \
    && rm -rf /var/lib/apt/lists/*

RUN curl -sL https://firebase.tools | bash

# set working directory
WORKDIR /workspace
