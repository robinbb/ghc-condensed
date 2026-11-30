{-# LANGUAGE ForeignFunctionInterface #-}
{-# LANGUAGE TemplateHaskell #-}

import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.List (unlines)
import Data.Function (($))
import Control.Monad (Monad(return, (>>=)))
import Data.Int (Int)
import System.IO (IO, print, writeFile)
import Language.Haskell.TH.Syntax
import System.IO (hFlush, stdout)

foreign import ccall foo :: Int -> IO Int

do fpIn <- addTempFile "c"
   let cSrc = (unlines [ "#include <stdio.h>"
                       , "int foo(int x) {"
                       , "  printf(\"calling f(%d)\\n\",x);"
                       , "  fflush(stdout);"
                       , "  return 1 + x;"
                       , "}"
                       ])
   runIO $ writeFile fpIn cSrc
   addForeignFilePath LangC fpIn
   return []

main :: IO ()
main = do
  foo 2 >>= print
  hFlush stdout
