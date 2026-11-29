{-# OPTIONS -fwarn-unused-imports #-}
-- !!! test unused import warning
import Control.Monad (Monad(return))
import System.IO (IO)
import Data.Tuple
main = return () :: IO ()
