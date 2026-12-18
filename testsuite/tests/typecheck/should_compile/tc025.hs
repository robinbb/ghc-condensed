module ShouldSucceed where

import Data.Bool (Bool(True))

g x = f (f True x) x where f x' y = if x' then y else (f x' y)
