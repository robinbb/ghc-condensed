{-# OPTIONS_GHC -Werror -Wunused-top-binds #-}
module Main (main, T(MkT)) where

import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (IO)

data T = MkT { _x :: Int }

main :: IO ()
main = return ()
