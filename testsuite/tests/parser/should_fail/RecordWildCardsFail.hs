
module RecordWildCardsFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo = Foo { a :: Int }

foo :: Foo -> Int
foo Foo{..} = a
