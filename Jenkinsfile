pipeline {
    agent {
        docker {
            image 'cimg/node:22.17.0'
            args '-u root'
        }
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        CORTEX_API_URL = 'https://api-acplcorextcloudlab.xdr.in.paloaltonetworks.com'
        REPO_ID = 'REPLACE_WITH_GITHUB_OWNER/REPLACE_WITH_REPOSITORY'
        REPO_BRANCH = 'main'
        REPO_URL = 'REPLACE_WITH_GITHUB_REPOSITORY_URL'
    }

    stages {
        stage('Install tools') {
            steps {
                sh '''
                    set -eu
                    apt-get update
                    apt-get install -y --no-install-recommends curl jq git ca-certificates
                    rm -rf /var/lib/apt/lists/*
                '''
            }
        }

        stage('Checkout source') {
            steps {
                checkout scm
                sh '''
                    set -eu
                    echo "Checked out source:"
                    git rev-parse --show-toplevel
                    git rev-parse --abbrev-ref HEAD || true
                    test -f package.json
                    test -f app.js
                '''
            }
        }

        stage('Download Cortex CLI') {
            steps {
                withCredentials([
                    string(credentialsId: 'CORTEX_API_KEY', variable: 'CORTEX_API_KEY'),
                    string(credentialsId: 'CORTEX_API_KEY_ID', variable: 'CORTEX_API_KEY_ID')
                ]) {
                    sh '''
                        set -eu
                        set +x
                        response="$(curl --fail --silent --show-error --location                           "$CORTEX_API_URL/public_api/v1/unified-cli/releases/download-link?os=linux&architecture=amd64"                           --header "Authorization: $CORTEX_API_KEY"                           --header "x-xdr-auth-id: $CORTEX_API_KEY_ID")"
                        download_url="$(printf '%s' "$response" | jq -er '.signed_url')"
                        curl --fail --silent --show-error --location                           "$download_url" --output cortexcli
                        chmod +x cortexcli
                        ./cortexcli --version
                    '''
                }
            }
        }

        stage('Cortex Cloud Code Scan') {
            steps {
                withCredentials([
                    string(credentialsId: 'CORTEX_API_KEY', variable: 'CORTEX_API_KEY'),
                    string(credentialsId: 'CORTEX_API_KEY_ID', variable: 'CORTEX_API_KEY_ID')
                ]) {
                    sh '''
                        set -eu
                        set +x
                        ./cortexcli                           --api-base-url "$CORTEX_API_URL"                           --api-key "$CORTEX_API_KEY"                           --api-key-id "$CORTEX_API_KEY_ID"                           code scan                           --directory "$WORKSPACE"                           --repo-id "$REPO_ID"                           --branch "$REPO_BRANCH"                           --source "JENKINS"                           --repo-url "$REPO_URL"
                    '''
                }
            }
        }
    }

    post {
        always {
            echo 'Cortex Cloud Jenkins POC pipeline finished. Review the console log and Cortex Cloud findings.'
        }
    }
}
