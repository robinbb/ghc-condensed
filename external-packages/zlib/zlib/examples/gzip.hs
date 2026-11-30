module Main where

import Control.Monad (fail, (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (all, init, map, replicate, zip, zipWith, (++))
import Data.Maybe (Maybe(Just))
import Data.Either (Either(Left, Right), either)
import Data.Bool (Bool(False, True), (&&), (||))
import Data.Function (id, ($), (.))
import Control.Monad (Monad(return, (>>=)))
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord((>), (>=)))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (FilePath, IO)
import Prelude (Integral(div), Num((+)))

import qualified Data.ByteString.Lazy as B
import qualified Codec.Compression.GZip as GZip

main = B.interact $ GZip.compressWith GZip.defaultCompressParams {
                      GZip.compressLevel = GZip.BestCompression
                    }
