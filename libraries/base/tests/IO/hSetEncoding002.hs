-- test for #4066

import Prelude
import System.IO

import GHC.IO.FD as FD (stdout)
import GHC.IO.Handle ( mkDuplexHandle )

main = do
  h <- mkDuplexHandle FD.stdout "stdout" Nothing noNewlineTranslation
  hSetEncoding h utf8
  hPutStrLn h "ö"
  hClose h
