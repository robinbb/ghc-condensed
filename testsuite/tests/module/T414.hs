-- should fail, Main must *export* main (#414)
module Main () where
import Control.Monad (Monad(return))
import System.IO (IO)
main = return ()
