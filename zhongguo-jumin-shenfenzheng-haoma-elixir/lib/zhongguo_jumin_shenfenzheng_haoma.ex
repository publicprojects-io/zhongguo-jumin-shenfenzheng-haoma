defmodule PublicProjects.ZhongguoJuminShenfenzhengHaoma do
  @moduledoc ~S"""
  Validates the Resident Identity Card Number of China (居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ)).

  Eighteen characters under national standard GB 11643. The first six digits encode the region of
  registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence
  number whose last digit's parity encodes sex (odd male, even female); the eighteenth character
  is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen
  digits — a value of 10 is written as the letter X.

  Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a
  check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in
  10X98765432 (ISO 7064 MOD 11-2).

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:date`: the embedded date of birth is not a real calendar date.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.ZhongguoJuminShenfenzhengHaoma.validate("11010519491231002X")
      :ok
      iex> PublicProjects.ZhongguoJuminShenfenzhengHaoma.validate("§1010519491231002X")
      {:error, :characters}
      iex> PublicProjects.ZhongguoJuminShenfenzhengHaoma.compact("11010519491231002X")
      "11010519491231002X"

  This module is the Elixir twin of the Rust crate `zhongguo-jumin-shenfenzheng-haoma`: same
  rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Resident Identity Card Number (China) that has passed `validate/1`, held in its compact form.
  Make one with `parse/1` or `parse!/1`; two spellings of one identifier give equal structs.
  """
  @type t :: %__MODULE__{value: String.t()}

  @typedoc """
  Why an identifier failed validation: which rule it broke. The kinds are the same in every
  identifier package of this family, and match the Rust crates' `Error` variants:

  * `:characters`: Characters that cannot appear in this identifier. For this identifier: a
    character outside the identifier's alphabet, such as a letter where only digits belong, a
    lower-case letter, or a symbol.
  * `:length`: The wrong number of characters. For this identifier: too few or too many characters
    once separators are removed.
  * `:checksum`: The check digit or check letter does not match. For this identifier: the check
    digit or check letter does not match the rest of the number, which usually means a typing
    mistake.
  * `:date`: An embedded date of birth that is not a real calendar date. For this identifier: the
    embedded date of birth is not a real calendar date.
  * `:structure`: Another structural rule of the scheme (an unassigned prefix, a reserved block,
    an impossible serial). Never reported by this identifier; it exists so that every identifier
    package has the same error kinds.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.ZhongguoJuminShenfenzhengHaoma.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.ZhongguoJuminShenfenzhengHaoma.describe(kind)` and never contains any part of
    the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.ZhongguoJuminShenfenzhengHaoma.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.ZhongguoJuminShenfenzhengHaoma.describe(kind)
  end

  @doc ~S"""
  Validates a Resident Identity Card Number (China). The value is first reduced to its compact
  form; the rules then run in order and the first one broken is returned as `{:error, kind}`.
  Returns `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.ZhongguoJuminShenfenzhengHaoma.validate("11010519491231002X")
      :ok
      iex> PublicProjects.ZhongguoJuminShenfenzhengHaoma.validate("§1010519491231002X")
      {:error, :characters}
  """
  @spec validate(String.t()) :: :ok | {:error, kind()}
  def validate(value) when is_binary(value) do
    # Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(compact_unchecked(value))
  end

  @doc ~S"""
  Returns `true` when `validate/1` accepts the identifier.

  ## Examples

      iex> PublicProjects.ZhongguoJuminShenfenzhengHaoma.valid?("11010519491231002X")
      true
      iex> PublicProjects.ZhongguoJuminShenfenzhengHaoma.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier as the validator reads it:
  separators removed (none; the value is taken exactly as given); nothing else is touched. It
  never fails: validation, not normalization, decides whether a value is acceptable. Applying it
  twice gives the same result as applying it once.

  ## Examples

      iex> PublicProjects.ZhongguoJuminShenfenzhengHaoma.compact("11010519491231002X")
      "11010519491231002X"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.ZhongguoJuminShenfenzhengHaoma.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.ZhongguoJuminShenfenzhengHaoma` struct.

  ## Examples

      iex> PublicProjects.ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X")
      {:ok, %PublicProjects.ZhongguoJuminShenfenzhengHaoma{value: "11010519491231002X"}}
      iex> PublicProjects.ZhongguoJuminShenfenzhengHaoma.parse("§1010519491231002X")
      {:error, :characters}
  """
  @spec parse(String.t()) :: {:ok, t()} | {:error, kind()}
  def parse(value) when is_binary(value) do
    case validate(value) do
      :ok -> {:ok, %__MODULE__{value: compact_unchecked(value)}}
      {:error, kind} -> {:error, kind}
    end
  end

  @doc ~S"""
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.ZhongguoJuminShenfenzhengHaoma.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.ZhongguoJuminShenfenzhengHaoma.parse!("11010519491231002X"))
      "11010519491231002X"
      iex> PublicProjects.ZhongguoJuminShenfenzhengHaoma.parse!("§1010519491231002X")
      ** (PublicProjects.ZhongguoJuminShenfenzhengHaoma.Error) characters that cannot appear in this identifier
  """
  @spec parse!(String.t()) :: t()
  def parse!(value) when is_binary(value) do
    case parse(value) do
      {:ok, id} -> id
      {:error, kind} -> raise Error, kind: kind
    end
  end

  defimpl String.Chars do
    def to_string(%{value: value}), do: value
  end

  # -------------------------------------------------------------------------------------------
  # The validator. It receives the compact form and applies the scheme's rules in order,
  # returning the first rule broken as {:error, kind}, or :ok when every rule passes. It
  # returns exactly what the Rust crate's validator returns for the same input.

  defp validate_compact(s) do
    n = byte_size(s)
    # Character set: all digits, except that the last character (the check) may be X, which
    # stands for the value 10. Lower-case x or any other character is Characters.
    shape =
      n > 0 and
        Enum.all?(:binary.bin_to_list(binary_part(s, 0, n - 1)), &(&1 in ?0..?9)) and
        (:binary.at(s, n - 1) in ?0..?9 or :binary.at(s, n - 1) == ?X)

    cond do
      not shape ->
        {:error, :characters}

      # Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
      n != 18 ->
        {:error, :length}

      # Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
      # full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
      # exactly; a date that does not exist is Date.
      not is_calendar_date(
        field(binary_part(s, 6, 4)),
        field(binary_part(s, 10, 2)),
        field(binary_part(s, 12, 2))
      ) ->
        {:error, :date}

      true ->
        # Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
        # MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
        weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
        # The weighted sum modulo 11 selects the check character.
        index = rem(weighted_sum(digits_of(binary_part(s, 0, 17)), weights), 11)
        # Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
        # down to 2. The selected character must equal the 18th, else Checksum.
        if :binary.at("10X98765432", index) == :binary.at(s, 17),
          do: :ok,
          else: {:error, :checksum}
    end
  end

  defp compact_unchecked(value) do
    # The number has no separators to strip, so the value is used exactly as given.
    value
  end

  # -------------------------------------------------------------------------------------------
  # Private helpers. Each identifier package carries its own copy of the helpers it uses, so
  # the packages share no code and have no dependencies.

  # The value of each byte of an all-digit string, as a list.
  defp digits_of(s) do
    for <<b <- s>>, do: rem(b + 208, 256)
  end

  # The decimal value of an all-digit string; long input saturates at 2^64 - 1, as Rust's u64.
  defp number(s) do
    for <<b <- s>>, reduce: 0 do
      n -> min(n * 10 + rem(b + 208, 256), 18_446_744_073_709_551_615)
    end
  end

  # The decimal value of a short all-digit field (a day, a month, a year); saturates at 2^32 - 1.
  defp field(s) do
    min(number(s), 4_294_967_295)
  end

  # The sum of each digit times its weight, over as many digits as there are weights.
  defp weighted_sum(digits, weights) do
    digits |> Enum.zip(weights) |> Enum.map(fn {d, w} -> d * w end) |> Enum.sum()
  end

  # True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
  defp is_calendar_date(year, month, day) do
    leap = (rem(year, 4) == 0 and rem(year, 100) != 0) or rem(year, 400) == 0

    last =
      case month do
        m when m in [1, 3, 5, 7, 8, 10, 12] -> 31
        m when m in [4, 6, 9, 11] -> 30
        2 -> if leap, do: 29, else: 28
        _ -> 0
      end

    day >= 1 and day <= last
  end
end
