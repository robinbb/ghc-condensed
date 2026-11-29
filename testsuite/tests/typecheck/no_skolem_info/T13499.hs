{-# LANGUAGE StaticPointers #-}

import Control.Monad (Monad(return))
import System.IO (IO)
import Data.Typeable (Typeable)
import GHC.StaticPtr (StaticPtr)

f :: Typeable a => StaticPtr (a -> a)
f = static (\a -> _)

main :: IO ()
main = return ()
