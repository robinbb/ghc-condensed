
module T1792_imports (B.putStr, z, zipWith) where

import Prelude

import qualified Data.ByteString as B (putStr, readFile)

z = B.readFile
