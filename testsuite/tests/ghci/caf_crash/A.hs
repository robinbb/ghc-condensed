module A (caf, mainx, square) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import B (idd)

caf :: Int
caf = 23423

mainx :: IO ()
mainx = do
    putStrLn $ show (caf + idd)
    putStrLn "Hello"
    putStrLn "World"

square :: IO Int
square = do
    let ss = "I'm a square"
    putStrLn $ ss
    return $ length ss
