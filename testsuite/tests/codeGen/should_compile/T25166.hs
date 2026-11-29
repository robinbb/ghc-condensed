module Test where

import Data.Bool (Bool(True))

data A = A | B | C

data D = D !Bool {-# UNPACK #-} !A

foo = D True B
