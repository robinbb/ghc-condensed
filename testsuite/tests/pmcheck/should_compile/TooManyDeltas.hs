-- | The functions here exploit matches of arity 2 that split the uncovered
-- set in two. Too many for -fmax-pmcheck-models=0! GHC went on with the
-- unrefined set and warned, with false positives on exhaustivity, redundant
-- clauses reported as inaccessible and redundant matches not reported. In
-- this compiler a match that reaches the limit is an error naming the
-- flag, and desugaring stops there; the desugarer takes a module's
-- bindings last first, so h is reported, g and f are not.
module TooManyDeltas where

data T = A | B

-- | Never checked: GHC reported that a clause for _ _ is missing.
f :: T -> T -> ()
f A A = ()

-- | Never checked: GHC reported the third clause as inaccessible, when
-- really it is redundant.
g :: T -> T -> ()
g _ A = ()
g A A = ()
g A A = ()
g _ _ = ()

-- | Reaches the limit: the error, at which desugaring stops. GHC failed to
-- report that the second clause is redundant.
h :: T -> T -> ()
h A A = ()
h A A = ()
h _ _ = ()
