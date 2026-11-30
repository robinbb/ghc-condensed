{-# LANGUAGE OverloadedStrings #-}

import Data.Eq ((==))
import Control.Monad ((>>))
import Data.String (fromString)
import System.IO (IO, putStrLn)
import qualified Data.ByteString as B

main :: IO ()
main = do
   case "foo" of
      ('f':_)     -> putStrLn "A"
      ('f':'o':_) -> putStrLn "B"
      "bar"       -> putStrLn "C"

   case "foo" of
      "foo" -> putStrLn "A"
      "bar" -> putStrLn "B"
      "baz" -> putStrLn "C"

   case ("foo" :: B.ByteString) of
      "foo" -> putStrLn "A"
      "bar" -> putStrLn "B"
      "baz" -> putStrLn "C"
