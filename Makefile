# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: wayden <wayden@student.42.fr>              +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2025/08/29 12:26:00 by wayden            #+#    #+#              #
#    Updated: 2025/08/29 16:14:26 by wayden           ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

DOCKER_COMPOSE_FILE = srcs/docker-compose.yml 
USER = therodri
DATA_PATH = /home/${USER}/data #place to store every dockers persistent data

all : up

up:
	@echo "Creating data directories..."
	@sudo mkdir -p $(DATA_PATH)/wordpress 
#-p creating parent directories if necessary and sudo cause /home/user/data could potentialy require permissions
	@sudo mkdir -p $(DATA_PATH)/mariadb 
	@sudo chown -R $(USER):$(USER) $(DATA_PATH)
	@docker-compose -f $(DOCKER_COMPOSE_FILE) up -d --build 
#-f speicify the .yml file -d background mode --build rebuild docker image if necessary

down:
	@echo "Stopping services..."
	@docker-compose -f $(DOCKER_COMPOSE_FILE) down

clean: down
	@echo "Cleaning up..."
	@docker-compose -f $(DOCKER_COMPOSE_FILE) down --rmi all --volumes --remove-orphans
# --rmi all remove all images --volumes removes volumes -- removes orphans supprime les conteneur orphelins
	@docker system prune -af
# @sudo rm -rf $(DATA_PATH) 
# removing persistent data idk if i should put that here tho


.PHONY: all up down clean re logs ps