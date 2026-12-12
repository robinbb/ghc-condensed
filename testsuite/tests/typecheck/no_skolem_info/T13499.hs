{-# LANGUAGE StaticPointers #-}

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Control.Monad (Monad(return))
import System.IO (IO)
import Data.Typeable (Typeable)
import GHC.StaticPtr (StaticPtr)

f :: Typeable a => StaticPtr (a -> a)
f = static (\_a -> _)

main :: IO ()
main = return ()
