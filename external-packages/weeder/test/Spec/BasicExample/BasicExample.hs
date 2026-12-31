module Spec.BasicExample.BasicExample where

import Prelude

unrelated :: Int
unrelated = 3

dependency :: Int
dependency = 1

root :: Int
root = dependency + 1
