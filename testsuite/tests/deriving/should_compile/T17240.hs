module T17240 where

import Data.Char (Char)
import Data.Eq (Eq)
import Data.Int (Int)

data T = A | B Int | C Char | D Int deriving Eq

data Nullary = X | Y | Z deriving Eq
