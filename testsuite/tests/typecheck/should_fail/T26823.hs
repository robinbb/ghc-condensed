
module T26823 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import System.IO (IO)
import Prelude (Num((+), (-)), seq)

allocArray :: Int -> IO ()
allocArray n = do
  let
    !off    = 18
    !size   = 8
    !vecAli = size

    !rem   = off `rem` vecAli
    !start = if rem == 0 then off else off + ( vecAli - rem )

  start `seq` return ()
