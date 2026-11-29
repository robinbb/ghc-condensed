{-# OPTIONS -fplugin Echo #-}
{-# OPTIONS -fplugin-opt Echo:A #-}
{-# OPTIONS -fplugin Echo  #-}
{-# OPTIONS -fplugin-opt Echo:B #-}

module Main where

import Control.Monad (Monad(return))
import System.IO (IO)
import Prelude (undefined)

foo :: IO a
foo = undefined

bar :: IO a
bar = undefined

main :: IO ()
main = return ()
