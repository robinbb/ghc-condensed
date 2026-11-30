{-# LANGUAGE UnicodeSyntax #-}

import Control.Monad ((>>=), (>>))
import Data.Function (($))
import Control.Monad (Monad(return))
import Text.Show (Show(show))
import System.IO (putStrLn)
import Control.Exception
import GHC.Conc

main = do
  ms1 ← getMaskingState
  atomically $ (throwSTM Overflow) `catchSTM`
               (\(e ∷ SomeException) → return ())
  ms2 ← getMaskingState
  putStrLn $ show (ms1, ms2)
