-- Test for trac #552

module Test where

import Data.Eq (Eq)
import Text.Show (Show)
import Prelude (Num(abs, fromInteger, negate, signum, (*), (+)), error)

default (T)

data T = T
    deriving (Eq, Show)

instance Num T where
    fromInteger _ = T
    (+)    = error "urk"
    (*)    = error "urk"
    abs    = error "urk"
    signum = error "urk"
    negate = error "urk"

-- Typing 3 at the ghci prompt should print T

