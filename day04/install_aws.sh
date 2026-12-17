#!/bin/bash

<<task
# Connect Aws with shell script by Install Aws CLI
# Launch instance
# Check if instance is in running state
task

set -euo pipefail

KEY_NAME="shell-scripting-for-devops-key"
SECURITY_GROUP="sg-03e711da00752e309"
INSTANCE_TYPE="t3.micro"
INSTANCE_ID=""

install_aws_cli(){
    echo "Installing AWS CLI v2 on Linux..."
    # Download and install AWS CLI v2
    curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    sudo apt-get install -y unzip &> /dev/null
    unzip -q awscliv2.zip
    sudo ./aws/install --update
    # Verify installation
    aws --version
    # Clean up
    rm -rf awscliv2.zip ./aws
}

create_instance(){
    echo "Fetching latest Ubuntu 24.04 AMI..."
    
    local INSTANCE_NAME="Devops-Automation-server"
    local LATEST_UBUNTU_AMI
    LATEST_UBUNTU_AMI=$(aws ec2 describe-images --owners 099720109477 --filters "Name=name,Values=ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*" "Name=state,Values=available" --query "sort_by(Images, &CreationDate)[-1].ImageId" --output text)

    echo "Creating Instance using AMI: $LATEST_UBUNTU_AMI"
    INSTANCE_ID=$(aws ec2 run-instances --image-id "$LATEST_UBUNTU_AMI" --instance-type "$INSTANCE_TYPE" --key-name "$KEY_NAME" --security-group-ids "$SECURITY_GROUP" --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$INSTANCE_NAME}]" --query "Instances[0].InstanceId" --output text)

    if [ -z "$INSTANCE_ID" ]; then
        echo "Error: Failed to create Instance"
        exit 1
    fi
    echo "Instance created successfully! ID: $INSTANCE_ID"
}

check_instance_state(){
    echo "Checking instance state..."
    #loop continue till instance state will be running
    local counter=1
    local STATE
    while [[ $counter -le 10 ]]; do
        STATE=$(aws ec2 describe-instances --instance-ids "$INSTANCE_ID" --query "Reservations[*].Instances[*].State.Name" --output text)
        echo "Current status: $STATE"

        if [[ "$STATE" == "running" ]]; then
            echo "Instance created and started running!"
            break
        fi
	((counter++))
        echo "Waiting for instance to start... sleeping for 5 seconds"
        sleep 5
    done

    if [[ $counter -gt 10 ]]; then
	echo "Error: Instance failed to start running after 10 attempts." >&2
        return 1
    fi
}

if ! install_aws_cli; then
    echo "Error in installing Aws CLI"
    exit 1
fi

if ! create_instance; then
    echo "Error in creating intance"
    exit 1
fi

if ! check_instance_state; then
    echo "State failed"
    exit 1
fi
