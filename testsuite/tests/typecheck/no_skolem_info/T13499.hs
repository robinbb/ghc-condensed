{-# LANGUAGE StaticPointers #-}

import Prelude
import Data.Typeable (Typeable)
import GHC.StaticPtr (StaticPtr)

f :: Typeable a => StaticPtr (a -> a)
f = static (\_a -> _)

main :: IO ()
main = return ()
