{-# LANGUAGE PostfixOperators #-}

import Prelude (fromInteger)
import System.IO (IO, print)
import Prelude (Num(negate))
main :: IO ()
main = do
  print (42 `negate`)
