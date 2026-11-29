module SetupLib (printExampleTxt) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Paths_setup_lib

printExampleTxt :: IO ()
printExampleTxt = do
  ex <- getDataFileName "example.txt"
  exContents <- readFile ex
  putStrLn exContents
