module Main where
import Data.Eq ((==))
import Prelude (fromInteger)
import Data.Bool (Bool(False, True))
import Control.Monad (Monad(return))
import Data.Int (Int)
isOne :: Int -> Bool
isOne = \case 1 -> True
              _ -> False

main = return ()
