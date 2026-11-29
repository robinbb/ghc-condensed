
{-# LANGUAGE EmptyDataDecls #-}
-- ^ a U+00A0 no-break space
module Foo where

import Prelude (Num((+)))

v = 5 +  3
--     ^ a U+00A0 no-break space

