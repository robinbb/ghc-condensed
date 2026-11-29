{-# OPTIONS_GHC -Wunused-do-bind -fdefer-out-of-scope-variables #-}
module T17697 where

import Control.Monad (Monad(return))
import System.IO (IO)

main :: IO ()
main = do
    threadDelay 1
    return ()
