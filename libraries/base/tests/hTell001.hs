-- !!! Testing hGetPosn and hSetPosn
module Main(main) where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)

import Data.List ((++))
import Data.Function (($))
import Control.Monad (Monad(return))
import Text.Show (Show(show))
import Prelude (Num(negate, (+)))

import System.IO

getPosnAndPrint h = do
  x <- hTell h
  v <- hGetChar h
  putStrLn ("At position: " ++ show x ++ ", found: " ++ show v)
  return x

recordDoAndRepos :: Handle -> IO () -> IO ()
recordDoAndRepos h a = do
  x <- getPosnAndPrint h
  a 
  hSeek h AbsoluteSeek x
  _ <- getPosnAndPrint h
  return ()

recordDoAndRepos2 :: Handle -> IO () -> IO ()
recordDoAndRepos2 h a = do
  x <- getPosnAndPrint h
  a 
  hSeek h AbsoluteSeek x
  _ <- getPosnAndPrint h
  return ()

recordDoAndRepos3 :: Handle -> IO () -> IO ()
recordDoAndRepos3 h a = do
  x <- getPosnAndPrint h
  a 
  hSeek h SeekFromEnd (negate (x + 1))
  _ <- getPosnAndPrint h
  return ()

file = "hTell001.hs"

main :: IO ()
main = do
  h  <- openBinaryFile file ReadMode
  recordDoAndRepos h $
   recordDoAndRepos h $
    recordDoAndRepos h $
     recordDoAndRepos h $
      recordDoAndRepos h $
       putStrLn ""
  hClose h
  putStrLn "\nUsing hSeek/AbsoluteSeek: "
  h'  <- openBinaryFile file ReadMode
  recordDoAndRepos2 h' $
   recordDoAndRepos2 h' $
    recordDoAndRepos2 h' $
     recordDoAndRepos2 h' $
      recordDoAndRepos2 h' $
       putStrLn ""

  hClose h'
  putStrLn "\nUsing hSeek/SeekFromEnd: "
  putStrLn "(Don't worry if you're seeing differing numbers here, it might be down to '\\n' vs '\\r\\n')"
  h''  <- openBinaryFile file ReadMode
  recordDoAndRepos3 h'' $
   recordDoAndRepos3 h'' $
    recordDoAndRepos3 h'' $
     recordDoAndRepos3 h'' $
      recordDoAndRepos3 h'' $
       putStrLn ""
