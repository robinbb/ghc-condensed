
module Ccfail004A (NInt, NIO) where

import Data.Int (Int)
import System.IO (IO)

newtype NInt = NInt Int

newtype NIO a = NIO (IO a)

