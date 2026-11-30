-- Don't wrap literals that will be used at type Integer
import Data.Eq ((==))
import Prelude (fromInteger)
import Data.Int (Int)
import Text.Read (read)
import System.IO (print)
import Prelude (Integer)
f :: Integer -> Int
f n = case n of
  0x100000000000000000000000 -> 1
  0 -> 2
  _ -> 3

main = print (f (read "0"))
