
pipeline {
    agent any

    options {
        timestamps()
        skipDefaultCheckout(true)
    }

    environment {
        CORTEX_API_BASE_URL = 'https://api-acplcorextcloudlab.xdr.in.paloaltonetworks.com'
        REPO_ID = 'itsbittukumar/cortex-jenkins-poc'
        REPO_BRANCH = 'main'
    }

    stages {

        stage('Pre-check') {
            steps {
                sh '''
                    set -eu

                    echo "Checking required tools..."

                    command -v git
                    command -v curl
                    command -v jq
                    command -v node
                    command -v python3

                    node --version
                    python3 --version
                    git --version

                    python3 -m venv --help >/dev/null

                    echo "Pre-check completed."
                '''
            }
        }

        stage('Checkout Repository') {
            steps {
                checkout scm

                sh '''
                    set -eu

                    git config --global --add safe.directory "$WORKSPACE"

                    echo "Repository checkout successful."
                    git rev-parse --show-toplevel
                    git rev-parse --short HEAD
                '''
            }
        }

        stage('Download Cortex CLI') {
            steps {
                withCredentials([
                    string(credentialsId: 'CORTEX_API_KEY',
                           variable: 'CORTEX_API_KEY'),
                    string(credentialsId: 'CORTEX_API_KEY_ID',
                           variable: 'CORTEX_API_KEY_ID')
                ]) {
                    sh '''
                        set -eu
                        set +x

                        echo "Downloading Cortex CLI..."

                        RESPONSE=$(curl -fsSL \
                          "${CORTEX_API_BASE_URL}/public_api/v1/unified-cli/releases/download-link?os=linux&architecture=amd64" \
                          -H "Authorization: ${CORTEX_API_KEY}" \
                          -H "x-xdr-auth-id: ${CORTEX_API_KEY_ID}")

                        DOWNLOAD_URL=$(printf '%s' "$RESPONSE" | jq -er '.signed_url')

                        curl -fsSL "$DOWNLOAD_URL" -o cortexcli

                        chmod +x cortexcli

                        echo "Cortex CLI version:"
                        ./cortexcli --version
                    '''
                }
            }
        }

        stage('Cortex Cloud Code Scan') {
            steps {
                withCredentials([
                    string(credentialsId: 'CORTEX_API_KEY',
                           variable: 'CORTEX_API_KEY'),
                    string(credentialsId: 'CORTEX_API_KEY_ID',
                           variable: 'CORTEX_API_KEY_ID')
                ]) {
                    sh '''
                        set -eu
                        set +x

                        export CORTEX_API_KEY
                        export CORTEX_API_KEY_ID
                        export CORTEX_API_BASE_URL

                        echo "Starting Cortex Cloud code scan..."

                        ./cortexcli code scan \
                          --directory "$WORKSPACE" \
                          --repo-id "$REPO_ID" \
                          --branch "$REPO_BRANCH" \
                          --source "JENKINS" \
                          --create-repo-if-missing

                        echo "Cortex Cloud scan command completed."
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Pipeline completed successfully. Check Cortex Cloud for scan results.'
        }

        failure {
            echo 'Pipeline failed. Check the failed stage in Console Output.'
        }

        always {
            echo 'Cortex Cloud Jenkins POC execution finished.'
        }
    }
}
