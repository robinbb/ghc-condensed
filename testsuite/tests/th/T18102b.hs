{-# LANGUAGE TemplateHaskell #-}

import Data.Int (Int)
import System.IO (IO, print)
import T18102b_aux

x :: Int
x = $$(intQuote)

main :: IO ()
main = print x
