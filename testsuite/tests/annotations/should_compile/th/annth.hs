{-# LANGUAGE TemplateHaskell #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import Language.Haskell.TH

import AnnHelper
import TestModule
import TestModuleTH
import System.IO

main = do
  $(do
    anns <- traverseModuleAnnotations
    runIO $ print (anns :: [String])
    anns' <- reifyAnnotations (AnnLookupName 'testValue)
    runIO $ print (anns' :: [String])
    anns'' <- reifyAnnotations (AnnLookupName 'testValueTH)
    runIO $ print (anns'' :: [String])
    anns1 <- reifyAnnotations (AnnLookupName ''TestType)
    runIO $ print (anns1 :: [String])
    anns2 <- reifyAnnotations (AnnLookupName ''TestTypeTH)
    runIO $ print (anns2 :: [String])
    anns3 <- reifyAnnotations (AnnLookupName 'TestType)
    runIO $ print (anns3 :: [String])
    anns4 <- reifyAnnotations (AnnLookupName 'TestTypeTH)
    runIO $ print (anns4 :: [String])
    [| return () |] )
  hFlush stdout
