module RnMultipleFixityFail where


import Prelude  -- prelude-imports: no dump; list the names by hand

($$) = ($)

infixr 4 $$
infixl 6 $$
