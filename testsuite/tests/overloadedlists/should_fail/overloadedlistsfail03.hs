{-# LANGUAGE OverloadedLists #-}

import Data.List (length)
import Data.Char (Char)
import System.IO (print)
main = print (length (['a',"b"] :: [Char]))
