module Ghost where

import Data.Bool (Bool(False, True))
import Data.Eq (Eq((==)))
import Text.Show (Show)

data X = A | B
    deriving (Show)

instance Eq X where
    A == A = True
    B == B = True
    _ == _ = False
