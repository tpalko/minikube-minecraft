#!/usr/bin/env python3 

import os
import sys 
import json 

opt_lookup = {
    '-w': 'world_name',    
    '-v': 'version',
    '-m': 'gamemode',
    '-p': 'target_platform',
    '--mods': 'mods'
}

def _usage():
    print(f'Usage:')
    print(f'\t{sys.argv[0]} add -v VERSION -w WORLD_NAME [OPTION]..')
    print(f'\t{sys.argv[0]} update -v VERSION -w WORLD_NAME [OPTION]..')
    print(f'\t{sys.argv[0]} delete -v VERSION -w WORLD_NAME')
    print(f'\t{sys.argv[0]} get OBJECT -v VERSION -w WORLD_NAME')
    print(f'\t{sys.argv[0]} list')
    print(f'\n\tOPTIONS / OBJECTS:')
    print('\t\t%s' % "\n\t\t".join([ "%s: %s" % (key, opt_lookup[key]) for (i, key) in enumerate(opt_lookup) ]))

def _lookup_world(worlds, version, world_name):
    version_worlds = [ w for w in worlds if w['version'] == version and w['world_name'] == world_name ]
    if len(version_worlds) > 0:
        return version_worlds[0]            
    return None 

if len(sys.argv) < 2:
    _usage()
    sys.exit(1)

opts = {}
args = []

skip = False 
for i, arg in enumerate(sys.argv[1:], 1):
    if skip:
        skip = False 
        continue
    if arg in opt_lookup.keys():
        opts[opt_lookup[arg]] = sys.argv[i+1]
        skip = True 
    else:
        args.append(arg)

action = None 
action_object = None

if len(args) > 0:
    action = args[0]

if len(args) > 1:
    action_object = args[1]

if (('version' not in opts or 'world_name' not in opts) and action in ['get', 'add', 'update', 'delete']) \
    or action not in ['get', 'add', 'update', 'delete', 'list'] \
    or action == 'get' and action_object is None:

    _usage()
    sys.exit(1)

env = {}

if not os.path.exists('.worlds'):
  with open('.worlds', 'w') as f:
    f.write(json.dumps({'worlds': []}, indent=4))

with open('.worlds', 'r') as f:
    env = json.loads(f.read())

if 'worlds' in env:
    
    if action == 'list':
        
        print(json.dumps(env['worlds'], indent=4))
        exit(0)
    
    version_world = _lookup_world(env['worlds'], version=opts['version'], world_name=opts['world_name'])

    if action == 'get':

        if not version_world:
            raise Exception(f'No world for version {opts["version"]}/{opts["world_name"]} to get object')
        elif action_object not in version_world:
            raise Exception(f'Found world for version {opts["version"]}/{opts["world_name"]} has no action_object {action_object}')
        
        print(version_world[action_object])

    else:

        if action == 'delete':
            if not version_world:
                raise Exception(f'No world for version {opts["version"]}/{opts["world_name"]} to delete')
            env['worlds'] = [ w for w in env['worlds'] if w['version'] != opts['version'] ]

        else:

            if action == 'update' and not version_world:
                raise Exception(f'No world for version {opts["version"]}/{opts["world_name"]} to update')
            elif action == 'add' and version_world:
                raise Exception(f'World for version {opts["version"]}/{opts["world_name"]} already exists')
            
            if not version_world:
                version_world = {}
                env['worlds'].append(version_world)
            
            version_world.update(opts)

            print(json.dumps(env, indent=4))

        with open('.worlds', 'wb') as f:
            f.write(json.dumps(env, indent=4).encode('utf-8'))
