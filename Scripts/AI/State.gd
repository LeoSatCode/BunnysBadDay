extends Node
class_name State

# Renomeado de 'owner' para 'actor' para evitar conflito com o Godot
var actor: CharacterBody2D

# Esta função é chamada UMA VEZ quando entramos neste estado
func enter():
	pass # Cada estado vai preencher isso

# Esta função é chamada UMA VEZ quando saímos deste estado
func exit():
	pass # Cada estado vai preencher isso

# Esta função é chamada a cada frame (para lógica que não envolve física)
func process(_delta):
	pass # Cada estado vai preencher isso

# Esta função é chamada a cada frame de física (para movimento)
func physics_process(_delta):
	pass # Cada estado vai preencher isso
