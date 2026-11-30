{-# OPTIONS_GHC -O #-}
module Main(main) where
import Prelude (fromInteger)
import System.IO (print)
import GHC.Exts
main = print 1
go (Ptr a) = a
