-- The contents of this file are irrelevant. It is merely
-- the target for compilation by the T7702Plugin, which
-- exhibits the space leak in #7702
module Main where

import Control.Monad (Monad(return))
import System.IO (IO)

main :: IO ()
main = return ()
