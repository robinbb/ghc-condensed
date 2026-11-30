module Main where

import Prelude (fromInteger)

import Data.List (length)
import Data.Eq (Eq((==)))
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (Integer, error)

import Data.Bits
import Control.Monad

main :: IO ()
main = unless (length (show (1 `shiftL` (1 `shiftL` 20) :: Integer)) == 315653)
              (error "Incorrect result for bignum calculation")
