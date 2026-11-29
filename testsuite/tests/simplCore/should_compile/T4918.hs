module T4918 where

import Data.List (map)

import T4918a

f1 = map (\() -> 'p') [()]
f2 = map (\() -> 'q') myEnum
