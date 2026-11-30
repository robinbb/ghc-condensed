{-# LANGUAGE OverloadedStrings #-}

import Data.String (fromString)
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Text (Text)
import Data.Csv

data Person = Person { name :: !Text, age :: !Int }

instance ToNamedRecord Person where
    toNamedRecord (Person name age) = namedRecord [
        "name" .= name, "age" .= age]
