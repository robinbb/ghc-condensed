{-# LANGUAGE TemplateHaskell #-}
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import qualified Types

-- splices in "string :: String"
$(Types.genCode)

main :: IO ()
main = putStrLn string
