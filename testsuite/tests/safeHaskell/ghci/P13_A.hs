module P13_A where

import Data.Bool (Bool(True))
import Data.Char (Char)

class Pos a where { res :: a -> Bool }

instance Pos [a] where { res _ = True }

instance Pos Char where { res _ = True }

