{-# LANGUAGE TemplateHaskell #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import Language.Haskell.TH.Syntax (ForeignSrcLang (LangCxx), addForeignSource)

$( do
    addForeignSource LangCxx "int test_two_cxx() { return TWO; }"
    pure []
 )

main :: IO ()
main = pure ()
