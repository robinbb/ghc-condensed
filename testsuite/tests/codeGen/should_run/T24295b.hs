{-# LANGUAGE GHC2021, UnboxedTuples #-}
module Main (main) where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.Either (Either(Left, Right))
import Data.Bool (otherwise)
import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import System.IO (IO, putStrLn)
import Prelude (Num((-)), error)

import Control.Exception

newtype Tricky = TrickyCon { unTrickyCon :: (# #) -> Tricky }

data StrictBox a = SBox !a !a

main :: IO ()
main = do
  let
    tricky :: Tricky
    {-# OPAQUE tricky #-}
    tricky = TrickyCon $ \(# #) -> TrickyCon $ \(# #) ->
      error "tricky called with at least two args"

    applyToN :: Int -> Tricky -> Tricky
    {-# OPAQUE applyToN #-}
    applyToN n a | n == 0    = a
                 | otherwise = applyToN (n - 1) a `unTrickyCon` (# #)

    val = applyToN 12345 tricky

  v <- try @ErrorCall $ evaluate (SBox val val)
  case v of
    Left _ -> pure ()
    Right _ -> putStrLn "unreachable"
