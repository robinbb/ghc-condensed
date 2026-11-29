{-# LANGUAGE OverloadedLists #-}

import Data.List (length)
import Data.Int (Int)
import System.IO (print)
main = print (length (['a'..(10 :: Int)] :: [Int]))
