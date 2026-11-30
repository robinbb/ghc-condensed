-- Testing showInt, lightly.

module Main(main) where

import Control.Monad ((>>))
import Prelude (fromInteger, negate)

import Data.Int (Int)
import Data.String (String)
import System.IO (putStrLn)
import Prelude (Integer, Integral(div))

import Numeric

showSignedInt :: Integral a => a -> String
showSignedInt x = showSigned (showInt) 0 x ""

main =
  do
   putStrLn (showInt (343023920121::Integer) [])
   putStrLn (showInt (3430239::Int) [])
   putStrLn (showInt (1212 :: Int) [])
   putStrLn (showSignedInt (591125662431 `div` (517::Int)))
   -- showInt just works over naturals, wrap it up inside
   -- a use of Numeric.showSigned to show negative nums.
   putStrLn (showSignedInt (-111::Int))
   putStrLn (showInt (232189458241::Integer) [])

