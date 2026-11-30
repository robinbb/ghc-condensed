module T5623 where

import Prelude (fromInteger)

import System.IO (IO)
import Prelude (Float, Num((+)))

import Foreign.Storable
import Control.Monad
import GHC.Ptr

foo :: Ptr Float -> IO Float
foo p = liftM2 (+) (peekElemOff q 0) (peekElemOff q 1)
  where
    q = p `plusPtr` 4
