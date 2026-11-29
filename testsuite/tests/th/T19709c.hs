{-# LANGUAGE TemplateHaskell #-}
{-# OPTIONS_GHC -Wincomplete-patterns -Werror #-}

module T19709c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$( do runIO $ putStrLn "compiling the splice"
      case tail "hello" of "hello" -> return [] )
