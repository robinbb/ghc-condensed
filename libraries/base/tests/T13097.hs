{-# LANGUAGE TypeApplications #-}
import Control.Monad ((>>))
import Prelude (fromInteger)
import System.IO (IO, print)
import Data.Ord

main :: IO ()
main = do
  print ((<) 10 20)
  print ((<) @(Down _) 10 20)
