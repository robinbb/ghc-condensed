module RecompExports4_N where
import RecompExports4_M (T(MkT, fld), C(meth))

-- an unused import is an error: the imported names are used once
_u = (MkT, fld, meth)

