-- Test newtype derived instances

import Data.Eq (Eq)
import Data.Int (Int)
import Text.Show (Show)
import System.IO (print)
import Prelude (Num(abs, fromInteger, negate, signum, (*), (+)), undefined)
newtype Age = MkAge Int deriving (Eq, Show)

instance Num Age where
  (+) (MkAge a) (MkAge b) = MkAge (a+b)
  (*)         = undefined
  negate      = undefined
  abs         = undefined
  signum      = undefined
  fromInteger = undefined

main = print (MkAge 3 + MkAge 5)
