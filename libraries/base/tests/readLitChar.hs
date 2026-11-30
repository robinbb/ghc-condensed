module Main (main)
where

import Control.Monad ((>>))

import Data.Function (($))
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import Data.Char (digitToInt, lexLitChar, readLitChar)

main :: IO ()
main =
    do putStrLn (show $ readLitChar "A")
       putStrLn (show $ readLitChar "'A'")
       putStrLn (show $ lexLitChar "A")
       putStrLn (show $ lexLitChar "'A'")
       putStrLn (show $ lexLitChar "\\243\\&1")
       putStrLn (show $ lexLitChar "a\\&1")
       putStrLn (show $ lexLitChar "a\\&\\&1")
       putStrLn (show $ lexLitChar "a\\&\\&")
