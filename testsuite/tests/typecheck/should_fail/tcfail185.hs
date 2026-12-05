-- See #1606

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Int -> Int -> Bool -> Bool -> Int -> Int
f a b = \ x y -> let { _y1 = y; _y2 = _y1; _y3 = _y2; _y4 = _y3; _y5 = _y4;
                       _y6 = _y5; _y7 = _y6 } in x






