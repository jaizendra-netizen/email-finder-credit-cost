#!/bin/sh
# Runs the two made-up example lookups from examples/lookups.txt.
set -e
gleam run -- estimate --people 1000 --found 70
gleam run -- estimate --people 5000 --found 60 --verify 100 --unknown 10 --mobiles 20 --from-search --team 3
