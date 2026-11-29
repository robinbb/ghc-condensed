{-# LANGUAGE Haskell2010 #-}
-- According to the Report this should reduce to (). However, in #18151 it was
-- reported that GHC bottoms.
import Data.Bool (Bool(True))
import System.IO (IO, print)
import Prelude (seq, undefined)
x :: ()
x = seq (True `undefined`) ()
{-# NOINLINE x #-}

main :: IO ()
main = do
  print x

