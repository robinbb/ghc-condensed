{-# LANGUAGE GHC2021 #-}
module CaretDiagnostics1 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (id)
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import System.IO (IO)
import Prelude (Num((+)))

main :: IO ()
main = do
  10000000000000000000000000000000000000 +
    2 +
      (3 :: Int)
  pure ("this is not an IO" + (            ))

  where

    _ = case id of
      "γηξ" -> (
        ) '0'

fóo :: Int
fóo = ()

tabby :: Int
tabby =         ()

tabby2 :: Int
tabby2 =                ()
