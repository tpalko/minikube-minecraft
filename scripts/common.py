#!/usr/bin/env python3 

import os 
import json 
import sys

def world_array():
    with open('.worlds', 'r') as f:
        worlds = json.loads(f.read())
    return "\n".join([ f'{w["version"]},{w["world_name"]}' for w in worlds['worlds'] ])

def print_world_array():
    print(world_array())

def version_array():
    with open('.versions', 'r') as f:
        versions = json.loads(f.read())
    return "\n".join([ v["version"] for v in versions['versions'] ])

def print_version_array():
    print(version_array())

def print_menu():
    
    worlds = world_array().split('\n')

    for i, world in enumerate(worlds, 1):
        print(f'{i} --> {world}')
    
    print(f'? [{len(worlds)}] ', end="")

    # selected = input()

    # if selected == "":
    #     selected = len(worlds)
    # selected = int(selected)
    # selected -= 1
    
    # print(worlds[selected])

def select_menu(*args):

    selection = int(args[0]) - 1

    worlds = world_array().split('\n')
    print(worlds[selection])

if __name__ == "__main__":

    fn_map = {
        'print_world_array': print_world_array,
        'print_version_array': print_version_array,
        'print_menu': print_menu,
        'select_menu': select_menu
    }

    fn = sys.argv[1]
    fn_map[fn](*sys.argv[2:])

