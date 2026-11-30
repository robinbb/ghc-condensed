
module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Parser (parse)
import System.IO (hPutStrLn, stderr)

main :: IO ()
main = do x <- getContents
          case parse x of
              Left e -> hPutStrLn stderr $ "Failed with: " ++ e
              Right t -> print t

