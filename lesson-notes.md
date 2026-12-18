## Notes on Claude Code

- The goal of these lessons is to understand principles and trade-offs between different agent architectures
- Running Claude Code give great results and higher costs and no control on how the work is done, how many agents are used, etc. 
- Increased context, messier input and drop in the task accuracy (Hong et al., Chroma Research, 2025). Not an issue for frontier (big) models but for smaller ones it is! 
- We can explicitly say to the main agent (terminal prompt) to spawn an agent
- We can chose a cheaper model to run simple tasks and use a bigger model for planning

### Comparison
![alt text](lesson-notes-data/image.png)
