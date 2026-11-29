{-# LANGUAGE TemplateHaskell #-}

module T10603 where

import Data.Maybe (Maybe(Just))
import Data.Function (($))
import System.IO (print)

main = print $ $([| case Just 'a' of Just a -> Just ((\x -> x) a) |])
