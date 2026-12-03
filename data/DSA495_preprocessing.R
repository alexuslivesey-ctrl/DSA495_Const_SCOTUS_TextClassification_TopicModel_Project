#----------------------------------------------------------
## ------------Open ended responses---------------------##
#----------------------------------------------------------
library(dplyr)

text_vars <- c("q145", "q147")

# Create logical flags for valid text responses
merged1 <- merged1 %>%
  mutate(
    across(
      all_of(text_vars),
      ~ !is.na(.) & nzchar(trimws(as.character(.))),
      .names = "responded_{.col}"
    )
  )

# Summarize counts per column
merged1 %>%
  summarise(across(starts_with("responded_"), ~ sum(., na.rm = TRUE)))


# View non-empty responses for q145
q145_responses <- merged1 %>%
  filter(responded_q145 == TRUE) %>%
  dplyr::select(q145)

# View non-empty responses for q147
q147_responses <- merged1 %>%
  filter(responded_q147 == TRUE) %>%
  dplyr::select(q147)

# Print the first 10 responses to the console
head(q145_responses, 10)


# Keep respondents who answered AT LEAST ONE question
combined_open <- merged1 %>%
  filter(responded_q145 == TRUE | responded_q147 == TRUE) %>%
  dplyr::select(q145, q147) # Add respondent ID if available, e.g., dplyr::select(id, q145, q147)

# Export to single CSV
write_csv(combined_open, "all_open_ended_responses.csv")


# Read in open ended data

OE <- read.csv("~/Library/CloudStorage/Dropbox/Constitutional Respect/Data/all_open_ended_responses.csv")

# Clean data

OE_clean <- OE %>%
  mutate(
    q145_clean_text = str_trim(q145),
    q147_clean_text = str_trim(q147)
  ) %>%
  filter(
    (!is.na(q145) & q145 != "") | 
      (!is.na(q147) & q147 != "")
  )

library(dplyr)
library(stringr)

library(dplyr)
library(stringr)

OE_clean <- OE %>%
  mutate(
    # Clean q145: Trim the massive whitespace. If it's empty or "NA", make it a clean NA
    q145 = str_trim(q145),
    q145 = if_else(q145 == "" | q145 == "NA", NA_character_, q145),
    
    # Clean q147: Do the exact same thing independently
    q147 = str_trim(q147),
    q147 = if_else(q147 == "" | q147 == "NA", NA_character_, q147)
  )

# Drops rows where BOTH are NA, keeps rows where at least one has text
library(tidyverse)
OE_cleaned <- read_csv("open_ended_cleaned.csv")

q145_resp <- OE_cleaned %>% filter(!is.na(q145))   # 323 rows
q147_resp <- OE_cleaned  %>% filter(!is.na(q147))   # 321 rows

OE_long <- OE_cleaned %>%
  pivot_longer(c(q145, q147), names_to = "question", values_to = "response",
               values_drop_na = TRUE)

write_csv(OE_long, "open_ended_responses.csv")


# import new text data 
up <- read.csv("~/Library/CloudStorage/Dropbox/Constitutional Respect/Data/TextAnalysis/open_responses_UP.csv")
# add constitutional respect scores
const_scores <- merged1 %>%
  dplyr::select(pid, BPconRespScore)

up <- up %>%
  left_join(const_scores, by = "pid")
write.csv(up, "open_ended_BP.csv")



# Split data for text analysis topic model

open_end_BP <- read.csv("~/Library/CloudStorage/Dropbox/Constitutional Respect/Data/open_ended_BP.csv")
q145_OE <- open_end_BP %>%
  filter(question == "q145")

write.csv(q145_OE, "q145_OE.csv")

q147_OE <- open_end_BP %>%
  filter(question == "q147")

write.csv(q147_OE, "q147_OE.csv")


# preprocess these data, Begin with legislative 
# 1. Build regex pattern for exact stopword matches
library(dplyr)
library(tidytext)
library(SnowballC)
library(dplyr)
library(tidytext)
library(SnowballC)

library(dplyr)
library(tidytext)

all_stopwords <- tibble(
  word = c(
    stop_words$word,
    "leane", "serve", "terms", "term", "limit", "limits",
    "like", "because",
    "court", "courts", "supreme", "justice", "justices",
    "judge", "judges", "become", "becomes", "becoming"
  )
)

clean_responses <- function(df) {
  cleaned <- df %>%
    mutate(.row_id = row_number()) %>%
    unnest_tokens(word, response, token = "words") %>%
    anti_join(all_stopwords, by = "word") %>%
    group_by(.row_id) %>%
    summarise(response_clean = paste(word, collapse = " "), .groups = "drop")
  
  df %>%
    mutate(.row_id = row_number()) %>%
    left_join(cleaned, by = ".row_id") %>%
    mutate(response = coalesce(response_clean, "")) %>%
    select(-response_clean, -.row_id)
}

q145_OE_clean <- clean_responses(q145_OE)
q147_OE_clean <- clean_responses(q147_OE)

write.csv(q145_OE_clean, "con.csv", row.names = FALSE)
write.csv(q147_OE_clean, "leg.csv", row.names = FALSE)

write.csv(q145_OE_clean, "q145_OE_clean.csv")
