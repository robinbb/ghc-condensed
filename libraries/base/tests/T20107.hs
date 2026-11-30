module Main where

import Prelude (fromInteger)

import Data.List (replicate)
import Data.Function (($), (.))
import Data.Foldable (Foldable(foldMap))

import Data.ByteString.Char8 (pack)
import Data.ByteString.Builder

import qualified Data.ByteString.Lazy as L

main =
  L.writeFile "out"
  . toLazyByteString . foldMap byteString
  . replicate 10000000 $ pack "text"
