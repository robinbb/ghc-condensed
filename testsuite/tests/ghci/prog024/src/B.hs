module B where

import A
bar = "Called bar"
_foo = foo  -- the script uses A's names through this import
