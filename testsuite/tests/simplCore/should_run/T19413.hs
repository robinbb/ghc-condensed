{-# OPTIONS_GHC -O1 #-}

import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)
import Data.Function (($))
import Control.Monad ((=<<))
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Num((+)))
import System.IO.Unsafe
import Data.IORef

{-# NOINLINE resourceId #-}
resourceId :: IO Int
resourceId = unsafePerformIO counter

counter :: IO (IO Int)
counter = do
    ref <- newIORef 0
    pure $ atomicModifyIORef' ref $ \i -> let j = i + 1 in (j, j)

main = do
    print =<< resourceId
    print =<< resourceId
