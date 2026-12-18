-- !!! Testing EOF (and the clearing of it)

module Main(main) where

import Control.Monad ((>>), (>>=))
import Prelude (fromInteger, negate)

import System.IO

main :: IO ()
main = do
   hdl <- openFile "hSeek002.hs" ReadMode
   flg <- hIsEOF hdl
   print flg
   hSeek hdl SeekFromEnd 0
   flg' <- hIsEOF hdl
   print flg'
   hSeek hdl SeekFromEnd (-1)
   flg'' <- hIsEOF hdl
   print flg''
   _ <- hGetChar hdl
   flg1 <- hIsEOF hdl
   print flg1
   hSeek hdl SeekFromEnd (-1)
   flg2 <- hIsEOF hdl
   print flg2
   hClose hdl
