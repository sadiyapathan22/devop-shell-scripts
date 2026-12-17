#!/bin/bash
DOCKER_COMPOSE="docker compose" 

if ( [ -n "$($DOCKER_COMPOSE ps -q)" ] ); then
	echo "Application is running"
else
	echo "Application is not running"
fi
