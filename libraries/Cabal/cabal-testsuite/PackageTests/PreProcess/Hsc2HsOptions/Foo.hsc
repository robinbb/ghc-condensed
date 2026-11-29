module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: Int
#ifdef TEST_OPTION
foo = #{const TEST_OPTION}
#else
foo = -1
#endif
