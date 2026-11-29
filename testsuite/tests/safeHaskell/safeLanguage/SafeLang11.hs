{-# LANGUAGE TemplateHaskell #-}
module Main where

import Data.List ((++))
import Data.Function (($))
import Text.Show (Show(show))
import System.IO (putStrLn)

import SafeLang11_A
import SafeLang11_B

$(mkSimpleClass ''A)

main = do
    let b = c :: A
    putStrLn $ "I have a value of A :: " ++ show b

