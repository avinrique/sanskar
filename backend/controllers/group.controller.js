import Group from "../models/group.model.js";

export async function createGroup(req, res) {
  try {
    const { name, description, icon } = req.body;
    const group = new Group({
      name,
      description,
      icon,
      createdBy: req.userId,
      members: [{ user: req.userId, role: 'admin' }],
    });
    await group.save();
    const populated = await Group.findById(group._id)
      .populate('members.user', 'fullname username email profilePicture')
      .populate('createdBy', 'fullname username email');
    res.status(201).json({ message: "Group created", group: populated });
  } catch (err) {
    res.status(500).json({ message: "Failed to create group" });
  }
}

export async function getGroups(req, res) {
  try {
    const groups = await Group.find({ 'members.user': req.userId })
      .populate('members.user', 'fullname username email profilePicture')
      .populate('createdBy', 'fullname username email')
      .sort({ updatedAt: -1 });
    res.json({ groups });
  } catch (err) {
    res.status(500).json({ message: "Failed to fetch groups" });
  }
}

export async function getGroupById(req, res) {
  try {
    const group = await Group.findById(req.params.id)
      .populate('members.user', 'fullname username email profilePicture')
      .populate('createdBy', 'fullname username email');
    if (!group) return res.status(404).json({ message: "Group not found" });
    res.json({ group });
  } catch (err) {
    res.status(500).json({ message: "Failed to fetch group" });
  }
}

export async function updateGroup(req, res) {
  try {
    const { name, description, icon } = req.body;
    const group = await Group.findOneAndUpdate(
      { _id: req.params.id, 'members.user': req.userId },
      { name, description, icon },
      { new: true }
    ).populate('members.user', 'fullname username email profilePicture');
    if (!group) return res.status(404).json({ message: "Group not found" });
    res.json({ message: "Group updated", group });
  } catch (err) {
    res.status(500).json({ message: "Failed to update group" });
  }
}

export async function deleteGroup(req, res) {
  try {
    const group = await Group.findOneAndDelete({
      _id: req.params.id,
      createdBy: req.userId,
    });
    if (!group) return res.status(404).json({ message: "Group not found or not authorized" });
    res.json({ message: "Group deleted" });
  } catch (err) {
    res.status(500).json({ message: "Failed to delete group" });
  }
}

export async function addMember(req, res) {
  try {
    const { userId } = req.body;
    const group = await Group.findById(req.params.id);
    if (!group) return res.status(404).json({ message: "Group not found" });

    const alreadyMember = group.members.some(m => m.user.toString() === userId);
    if (alreadyMember) return res.status(400).json({ message: "User is already a member" });

    group.members.push({ user: userId, role: 'member' });
    await group.save();

    const populated = await Group.findById(group._id)
      .populate('members.user', 'fullname username email profilePicture');
    res.json({ message: "Member added", group: populated });
  } catch (err) {
    res.status(500).json({ message: "Failed to add member" });
  }
}

export async function removeMember(req, res) {
  try {
    const { userId } = req.body;
    const group = await Group.findById(req.params.id);
    if (!group) return res.status(404).json({ message: "Group not found" });

    group.members = group.members.filter(m => m.user.toString() !== userId);
    await group.save();

    const populated = await Group.findById(group._id)
      .populate('members.user', 'fullname username email profilePicture');
    res.json({ message: "Member removed", group: populated });
  } catch (err) {
    res.status(500).json({ message: "Failed to remove member" });
  }
}
