{-# LANGUAGE OverloadedStrings #-}

import Data.String (fromString)
import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Hspec
import YesodStaticTest (specs)
import EmbedProductionTest (embedProductionSpecs)
import EmbedDevelTest (embedDevSpecs)
import FileGeneratorTests (fileGenSpecs)

main :: IO ()
main = hspec $ do
    specs
    embedProductionSpecs
    embedDevSpecs
    fileGenSpecs
