{-# LANGUAGE TemplateHaskellQuotes #-}

module A where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Language.Haskell.TH.Syntax ( Q, Exp )

a :: Q Exp
a = [| putStrLn "a" |]
