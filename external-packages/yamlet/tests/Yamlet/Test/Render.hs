module Yamlet.Test.Render (renderTests) where

import Data.String (fromString)
import GHC.Records (getField)

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.Tasty

import Yamlet.Test.Render.Attachment
import Yamlet.Test.Render.Comments
import Yamlet.Test.Render.Documents
import Yamlet.Test.Render.Properties
import Yamlet.Test.Render.Styles

renderTests :: TestTree
renderTests =
  testGroup
    "render"
    [ styleTests
    , documentTests
    , attachmentTests
    , commentTests
    , propertyTests
    ]
