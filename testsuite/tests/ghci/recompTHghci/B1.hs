{-# LANGUAGE TemplateHaskell #-}
module B where

import System.IO (print)

b = [| print 0 |]
