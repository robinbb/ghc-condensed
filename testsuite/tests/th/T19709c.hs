{-# LANGUAGE TemplateHaskell #-}
{-# OPTIONS_GHC -Werror #-}

module T19709c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$( do runIO $ putStrLn "compiling the splice"
      case drop 1 "hello" of "hello" -> return [] )
