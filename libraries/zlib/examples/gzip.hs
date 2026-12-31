module Main where

import Prelude

import qualified Data.ByteString.Lazy as B
import qualified Codec.Compression.GZip as GZip

main = B.interact $ GZip.compressWith GZip.defaultCompressParams {
                      GZip.compressLevel = GZip.BestCompression
                    }
