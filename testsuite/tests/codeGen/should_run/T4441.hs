module Main where

import Control.Monad ((>>=), (>>))

import Data.List ((++))
import Data.Function (($), (.))
import Control.Monad (Monad(return))
import Data.String (String)
import Text.Read (read)
import Text.Show (Show(show))
import Prelude (Double, Float, realToFrac)

import Numeric
import System.IO

main = do
 let d = read "2.0e-2" :: Double
 print $ "Float Version : " ++ (fToStr $ realToFrac d)
 print $ "Double Version: " ++ (dToStr d)

double :: IO Double
double = do
   x <- getLine
   return $ read x

dToStr :: Double -> String
dToStr d = show d

fToStr :: Float -> String
fToStr = (dToStr . realToFrac)
