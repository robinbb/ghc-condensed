module Library where

import Prelude  -- prelude-imports: no dump; list the names by hand

data A = ARecu B | ABase String deriving (Show)
data B = BRecu A | BBase Int deriving (Show)

info :: B
info = BBase 1
